import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:genkit/genkit.dart';
import 'package:schemantic/schemantic.dart';

import '../../../core/logging/safe_log.dart';
import '../domain/assistant_config.dart';
import '../domain/assistant_media.dart';
import '../domain/assistant_engine.dart';
import '../domain/assistant_tool.dart';
import '../domain/tool_executor.dart';
import '../domain/tool_parameters.dart';
import 'assistant_error_diagnostics.dart';

/// One model of the fallback chain.
typedef AssistantModel = ({String name, ModelRef ref});

/// [AssistantEngine] on Genkit (genkit 1.0.2): Genkit runs the model ⇄ tool
/// loop; every tool call is routed through [ToolExecutor] (validation,
/// permission re-check, caps, timeouts, safe error objects, result cards).
///
/// Resilience (per user message):
/// * overload (quota/429, unavailable/503, deadline) → retry the SAME model
///   with exponential backoff ([AssistantConfig.overloadRetries]);
/// * still failing, or the model is unknown (404) → next model of the chain
///   ([AssistantConfig.modelChain]);
/// * a model with [AssistantConfig.circuitBreakerThreshold] consecutive
///   overloads is skipped for [AssistantConfig.circuitBreakerCooldown];
/// * retry/fallback only happens if NO text of the failed attempt was shown,
///   so the user never sees a duplicated or half-replaced answer;
/// * only one turn runs at a time.
///
/// Models are injected as [ModelRef]s so production uses
/// `firebaseAI.gemini(...)` (genkit_firebase_ai → firebase_ai → Gemini
/// Developer API) and tests register fake models with `ai.defineModel`.
///
/// History lives only in memory for this session (system messages are
/// stripped and the localized instruction is re-sent each turn, so a language
/// change mid-session is respected).
class GenkitAssistantEngine implements AssistantEngine {
  GenkitAssistantEngine({
    required Genkit ai,
    required List<AssistantModel> models,
    required ToolExecutor executor,
    required String Function() systemInstruction,
    required this.config,
    Object? modelConfig,
    DateTime Function()? clock,
  }) : assert(models.isNotEmpty),
       _ai = ai,
       _models = models,
       _executor = executor,
       _system = systemInstruction,
       _modelConfig = modelConfig,
       _clock = clock ?? DateTime.now {
    _tools = [for (final t in executor.tools) _toGenkitTool(t)];
  }

  final Genkit _ai;
  final List<AssistantModel> _models;
  final ToolExecutor _executor;
  final String Function() _system;
  final Object? _modelConfig;
  final DateTime Function() _clock;
  final AssistantConfig config;
  late final List<Tool> _tools;

  final List<Message> _history = [];
  CancellationController? _cancel;

  /// Consecutive overload failures and "open until" per model name.
  final Map<String, int> _failures = {};
  final Map<String, DateTime> _openUntil = {};

  /// Read-only view (tests / debugging).
  List<Message> get history => List.unmodifiable(_history);

  /// Whether the circuit breaker currently skips [model].
  bool isCircuitOpen(String model) {
    final until = _openUntil[model];
    return until != null && _clock().isBefore(until);
  }

  bool get isBusy => _cancel != null;

  @override
  void cancel() => _cancel?.cancel('cancelled by user');

  @override
  void clear() {
    cancel();
    _history.clear();
    _executor.clarifications.clear(); // drops any pending question
  }

  @override
  Stream<AssistantEvent> send(
    String text, {
    List<AssistantImage> images = const [],
  }) {
    final out = StreamController<AssistantEvent>();
    if (isBusy) {
      // Single in-flight turn.
      out
        ..add(const AssistantFailed(AssistantFailureKind.rateLimited))
        ..close();
      return out.stream;
    }
    if (images.isNotEmpty && !config.supportsMedia) {
      // Never pretend: a model without image input cannot "see" them.
      out
        ..add(const AssistantFailed(AssistantFailureKind.invalidInput))
        ..close();
      return out.stream;
    }
    _run(text, images, out);
    return out.stream;
  }

  /// The prompt instruction for [transcribe] (never shown to the user).
  @visibleForTesting
  static const String transcriptionInstruction =
      'Transcribe this voice message exactly as spoken, in the language '
      'spoken (Arabic incl. Egyptian dialect, or English; keep mixed words as '
      'spoken). Output ONLY the transcript text: no quotes, no translation, '
      'no comments. If there is no intelligible speech, output nothing.';

  @override
  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  }) async {
    if (audio.isEmpty || !config.supportsMedia) {
      return const TranscriptionResult.failed(
        AssistantFailureKind.invalidInput,
      );
    }
    final media = MediaPart(
      media: Media(
        url: AssistantImage(bytes: audio, mimeType: mimeType).dataUrl,
        contentType: mimeType,
      ),
    );
    var last = AssistantFailureKind.unknown;
    for (final model in _models) {
      if (isCircuitOpen(model.name) && model != _models.last) continue;
      try {
        final r = await _ai
            .generate<dynamic, dynamic>(
              model: model.ref,
              promptParts: [TextPart(text: transcriptionInstruction), media],
              config: _modelConfig,
            )
            .timeout(config.toolTimeout);
        final failure = mapFinish(
          r.finishReason,
          r.error?.status,
          r.error?.message,
        );
        if (failure == null) {
          return TranscriptionResult.text(r.text.trim());
        }
        last = failure;
      } on TimeoutException {
        last = AssistantFailureKind.unavailable;
      } catch (e) {
        last = AssistantErrorDiagnosis.diagnose(cause: e).kind;
      }
      _debugLog('[${model.name}] transcription failed → ${last.name}');
      if (!_isOverload(last) && last != AssistantFailureKind.modelUnavailable) {
        break;
      }
    }
    return TranscriptionResult.failed(last);
  }

  static bool _isOverload(AssistantFailureKind k) =>
      k == AssistantFailureKind.quota || k == AssistantFailureKind.unavailable;

  Future<void> _run(
    String text,
    List<AssistantImage> images,
    StreamController<AssistantEvent> out,
  ) async {
    final cancel = _cancel = CancellationController();
    _executor.onActivity = (name, running) {
      if (!out.isClosed) out.add(AssistantToolActivity(name, running: running));
    };
    _executor.onStatus = (status) {
      if (!out.isClosed) out.add(AssistantToolStatus(status));
    };
    _executor.onQuestion = (q) {
      if (!out.isClosed) out.add(AssistantQuestionAsked(q));
    };
    var lastFailure = AssistantFailureKind.unknown;
    var retries = 0;
    try {
      for (var m = 0; m < _models.length; m++) {
        final model = _models[m];
        final isLast = m == _models.length - 1;
        if (isCircuitOpen(model.name) && !isLast) {
          _debugLog('circuit open, skipping ${model.name}');
          continue;
        }
        for (var attempt = 0; attempt <= config.overloadRetries; attempt++) {
          if (retries > 0 && !out.isClosed) {
            out.add(AssistantRetrying(model: model.name, attempt: retries));
          }
          final r = await _attempt(model, text, images, out, cancel);
          if (cancel.isCancelled) return;
          if (r.failure == null) {
            _failures.remove(model.name);
            _openUntil.remove(model.name);
            out.add(AssistantAnsweredBy(model.name, retries: retries));
            return;
          }
          lastFailure = r.failure!;
          final fallBack = lastFailure == AssistantFailureKind.modelUnavailable;
          if (r.streamedText || !(_isOverload(lastFailure) || fallBack)) {
            out.add(AssistantFailed(lastFailure));
            return;
          }
          retries++;
          if (fallBack) break; // unknown model: no point retrying it
          final n = (_failures[model.name] ?? 0) + 1;
          _failures[model.name] = n;
          if (n >= config.circuitBreakerThreshold) {
            _openUntil[model.name] = _clock().add(
              config.circuitBreakerCooldown,
            );
            _debugLog('circuit opened for ${model.name}');
            break;
          }
          if (attempt < config.overloadRetries) {
            final wait = config.retryBackoff * (1 << attempt);
            await Future.any([
              Future<void>.delayed(wait),
              cancel.token.whenCancelled,
            ]);
            if (cancel.isCancelled) return;
          }
        }
      }
      out.add(AssistantFailed(lastFailure));
    } finally {
      _executor
        ..onActivity = null
        ..onStatus = null
        ..onQuestion = null;
      if (identical(_cancel, cancel)) _cancel = null;
      await out.close();
    }
  }

  /// One model attempt through the genkit tool loop.
  Future<({AssistantFailureKind? failure, bool streamedText})> _attempt(
    AssistantModel model,
    String text,
    List<AssistantImage> images,
    StreamController<AssistantEvent> out,
    CancellationController cancel,
  ) async {
    _executor.startTurn();
    // Each attempt (incl. overload retries / fallback models) starts from
    // the same COMMITTED pending request; only a successful turn commits.
    _executor.clarifications.beginAttempt();
    var streamed = false;
    try {
      final stream = _ai.generateStream<dynamic, dynamic>(
        model: model.ref,
        system: _system(),
        messages: _trimmedHistory(),
        // Images go inline (data: URLs → Gemini InlineDataPart, verified in
        // genkit_firebase_ai 1.0.0 converters.dart) to the SAME provider.
        prompt: images.isEmpty ? text : null,
        promptParts: images.isEmpty
            ? null
            : [
                if (text.isNotEmpty) TextPart(text: text),
                for (final img in images)
                  MediaPart(
                    media: Media(url: img.dataUrl, contentType: img.mimeType),
                  ),
              ],
        tools: _tools,
        maxTurns: config.maxModelTurns,
        config: _modelConfig,
        cancel: cancel.token,
      );
      // Race the generation against the cancel token so Stop ends the turn
      // immediately even if the model call does not return promptly
      // (genkit_firebase_ai also aborts the HTTP request on cancel).
      final streamedDone = Completer<void>();
      final sub = stream.listen(
        (chunk) {
          if (cancel.isCancelled) return;
          if (chunk.role != null && chunk.role != Role.model) return;
          final t = chunk.text;
          if (t.isNotEmpty && !out.isClosed) {
            streamed = true;
            out.add(AssistantTextDelta(t));
          }
        },
        onError: (Object e, StackTrace st) {
          if (!streamedDone.isCompleted) streamedDone.completeError(e, st);
        },
        onDone: () {
          if (!streamedDone.isCompleted) streamedDone.complete();
        },
        cancelOnError: true,
      );
      await Future.any([streamedDone.future, cancel.token.whenCancelled]);
      if (cancel.isCancelled) {
        unawaited(sub.cancel());
        return (failure: null, streamedText: streamed);
      }
      final result = await Future.any<GenerateResult<dynamic>?>([
        stream.onResult,
        cancel.token.whenCancelled.then((_) => null),
      ]);
      if (result == null || cancel.isCancelled) {
        return (failure: null, streamedText: streamed);
      }
      var failure = mapFinish(
        result.finishReason,
        result.error?.status,
        result.error?.message,
      );
      if (failure != null) {
        if (result.finishReason == FinishReason.failed) {
          // Unwrap the cause chain: genkit_firebase_ai reports unrecognised
          // exceptions (e.g. App Check token failures) as INTERNAL.
          final d = AssistantErrorDiagnosis.diagnose(
            cause: result.cause,
            status: result.error?.status,
            message: result.error?.message,
          );
          failure = d.kind;
          _debugLog(
            '[${model.name}] turn failed: ${d.summary} → ${failure.name}',
            stackTrace: _stackOf(result.cause),
          );
        } else {
          _debugLog(
            '[${model.name}] turn ended: ${result.finishReason} → ${failure.name}',
          );
        }
        return (failure: failure, streamedText: streamed);
      }
      _history
        ..clear()
        ..addAll(
          _withoutOldMedia(result.messages.where((m) => m.role != Role.system)),
        );
      _executor.clarifications.commit();
      return (failure: null, streamedText: streamed);
    } catch (e, st) {
      if (cancel.isCancelled) return (failure: null, streamedText: streamed);
      final d = AssistantErrorDiagnosis.diagnose(cause: e);
      _debugLog(
        '[${model.name}] turn threw: ${d.summary} → ${d.kind.name}',
        stackTrace: st,
      );
      return (failure: d.kind, streamedText: streamed);
    }
  }

  /// Images are kept inline only for the most recent [keepMediaTurns] user
  /// messages that carry them (follow-up questions about "this image" still
  /// work); older ones are replaced by a short placeholder so every later
  /// turn does not re-send them (cost, size).
  static const int keepMediaTurns = 2;

  static const String mediaPlaceholder =
      '[An image was shared earlier in this conversation; it is no longer '
      'attached. Ask the user to attach it again if you need to see it.]';

  @visibleForTesting
  static List<Message> withoutOldMedia(Iterable<Message> messages) =>
      _withoutOldMedia(messages);

  static List<Message> _withoutOldMedia(Iterable<Message> messages) {
    final list = messages.toList();
    var kept = 0;
    for (var i = list.length - 1; i >= 0; i--) {
      final m = list[i];
      if (m.role != Role.user || !m.content.any((p) => p.isMedia)) continue;
      if (kept < keepMediaTurns) {
        kept++;
        continue;
      }
      list[i] = Message(
        role: m.role,
        content: [
          for (final p in m.content)
            if (!p.isMedia) p,
          TextPart(text: mediaPlaceholder),
        ],
        metadata: m.metadata,
      );
    }
    return list;
  }

  List<Message> _trimmedHistory() {
    if (_history.length <= config.maxHistoryMessages) return List.of(_history);
    // Keep the most recent messages, starting at a user message so tool
    // request/response pairs are never split.
    var start = _history.length - config.maxHistoryMessages;
    while (start < _history.length && _history[start].role != Role.user) {
      start++;
    }
    return _history.sublist(start);
  }

  Tool _toGenkitTool(AssistantTool t) {
    return Tool<Map<String, dynamic>, Map<String, dynamic>>(
      name: t.name,
      // + which parameters are required (ask) / defaulted (state it).
      description: t.description + ToolParamCatalog.describe(t.name),
      inputSchema: SchemanticType.from<Map<String, dynamic>>(
        jsonSchema: ToolParamCatalog.augmentSchema(t.name, t.parametersSchema),
        // Lenient on purpose: a throwing parse fails the whole generation;
        // real validation happens in ToolExecutor.
        parse: (json) =>
            json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{},
      ),
      fn: (input, ctx) async {
        // Never throws: errors come back as a ToolError JSON the model reads.
        final result = await _executor.execute(t.name, input);
        return ToolResult.response(Map<String, dynamic>.from(result));
      },
    );
  }

  /// Maps a finished generation to a failure, or null on success.
  @visibleForTesting
  static AssistantFailureKind? mapFinish(
    FinishReason reason,
    String? status,
    String? message,
  ) {
    if (reason == FinishReason.failed) return mapStatus(status, message);
    if (reason == FinishReason.blocked) return AssistantFailureKind.blocked;
    if (reason == FinishReason.aborted) {
      return AssistantFailureKind.tooManySteps;
    }
    return null;
  }

  @visibleForTesting
  static AssistantFailureKind mapStatus(String? status, String? message) {
    final s = (status ?? '').toUpperCase().replaceAll('_', '');
    final m = (message ?? '').toLowerCase();
    if (s == 'RESOURCEEXHAUSTED' || m.contains('quota')) {
      return AssistantFailureKind.quota;
    }
    if (s == 'PERMISSIONDENIED' ||
        s == 'UNAUTHENTICATED' ||
        m.contains('app check') ||
        m.contains('appcheck') ||
        m.contains('api has not been used') ||
        m.contains('not enabled')) {
      return AssistantFailureKind.notAuthorized;
    }
    if (s == 'FAILEDPRECONDITION' && m.contains('block')) {
      return AssistantFailureKind.blocked;
    }
    if (s == 'UNAVAILABLE' || s == 'DEADLINEEXCEEDED') {
      if (m.contains('socket') ||
          m.contains('host lookup') ||
          m.contains('network')) {
        return AssistantFailureKind.offline;
      }
      return AssistantFailureKind.unavailable;
    }
    return AssistantFailureKind.unknown;
  }

  /// Release-visible (Logcat tag `flutter`, prefix `[OnePosDiag]`) via
  /// [SafeLog]; `developer.log` alone never reaches Logcat in Release.
  /// Callers pass only model names, statuses, failure categories and the
  /// already-redacted error summary — never prompts, history, tokens or keys.
  static void _debugLog(String msg, {StackTrace? stackTrace}) =>
      SafeLog.info('ai_assistant.engine', msg, stackTrace: stackTrace);

  /// Stack trace of the innermost GenkitException in [cause], if any.
  static StackTrace? _stackOf(Object? cause) {
    Object? c = cause;
    StackTrace? st;
    for (var i = 0; i < 5 && c is GenkitException; i++) {
      st = c.stackTrace ?? st;
      c = c.cause;
    }
    return st;
  }
}
