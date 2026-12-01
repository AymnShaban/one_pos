import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:genkit/genkit.dart';

import '../models/assistant_config.dart';
import '../models/assistant_media.dart';
import 'assistant_engine.dart';
import 'tool_executor.dart';
import 'assistant_error_diagnostics.dart';
import 'genkit_failure_mapper.dart';
import 'genkit_history.dart';
import 'genkit_tool_adapter.dart';
import 'model_circuit_breaker.dart';
import 'genkit_transcriber.dart';
import 'genkit_turn_stream.dart';

export 'genkit_transcriber.dart' show AssistantModel;

part 'genkit_engine_attempt.dart';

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
    _tools = [
      for (final t in executor.tools) GenkitToolAdapter.from(t, executor),
    ];
    _breaker = ModelCircuitBreaker(
      threshold: config.circuitBreakerThreshold,
      cooldown: config.circuitBreakerCooldown,
      clock: _clock,
    );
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

  late final ModelCircuitBreaker _breaker;
  late final GenkitTranscriber _transcriber = GenkitTranscriber(
    ai: _ai,
    models: _models,
    modelConfig: _modelConfig,
    config: config,
    clock: _clock,
    isCircuitOpen: isCircuitOpen,
  );

  List<Message> get history => List.unmodifiable(_history);

  bool isCircuitOpen(String model) => _breaker.isOpen(model);

  bool get isBusy => _cancel != null;

  @override
  void cancel() => _cancel?.cancel('cancelled by user');

  @override
  void clear() {
    cancel();
    _history.clear();
    _executor.clarifications.clear();
  }

  @override
  Stream<AssistantEvent> send(
    String text, {
    List<AssistantImage> images = const [],
  }) {
    final rejected = isBusy
        ? AssistantFailureKind.rateLimited
        : (images.isNotEmpty && !config.supportsMedia)
        ? AssistantFailureKind.invalidInput
        : null;
    if (rejected != null) return Stream.value(AssistantFailed(rejected));
    final out = StreamController<AssistantEvent>();
    _run(text, images, out);
    return out.stream;
  }

  @visibleForTesting
  static const String transcriptionInstruction = GenkitTranscriber.instruction;

  @override
  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  }) => _transcriber.transcribe(audio, mimeType, busy: isBusy);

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
          GenkitFailureMapper.log('circuit open, skipping ${model.name}');
          continue;
        }
        for (var attempt = 0; attempt <= config.overloadRetries; attempt++) {
          if (retries > 0 && !out.isClosed) {
            out.add(AssistantRetrying(model: model.name, attempt: retries));
          }
          final r = await _attempt(model, text, images, out, cancel);
          if (cancel.isCancelled) return;
          if (r.failure == null) {
            _breaker.recordSuccess(model.name);
            out.add(AssistantAnsweredBy(model.name, retries: retries));
            return;
          }
          lastFailure = r.failure!;
          final fallBack = lastFailure == AssistantFailureKind.modelUnavailable;
          if (r.streamedText ||
              !(GenkitFailureMapper.isOverload(lastFailure) || fallBack)) {
            out.add(AssistantFailed(lastFailure));
            return;
          }
          retries++;
          if (fallBack) break;
          if (_breaker.recordFailure(model.name)) {
            GenkitFailureMapper.log('circuit opened for ${model.name}');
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

  static const int keepMediaTurns = GenkitHistory.keepMediaTurns;

  @visibleForTesting
  static AssistantFailureKind? mapFinish(
    FinishReason reason,
    String? status,
    String? message,
  ) => GenkitFailureMapper.mapFinish(reason, status, message);

  @visibleForTesting
  static AssistantFailureKind mapStatus(String? status, String? message) =>
      GenkitFailureMapper.mapStatus(status, message);
}
