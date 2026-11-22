import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import 'ask_user_tool.dart';
import 'assistant_config.dart';
import 'assistant_tool.dart';
import 'assistant_ui_result.dart';
import 'clarification.dart';
import 'generic_result_mapper.dart';
import 'tool_args_validator.dart';
import 'tool_parameters.dart';

/// Called when a tool starts / ends (drives the "checking data…" status).
typedef ToolActivityListener = void Function(String toolName, bool running);

/// Called with the status of a tool call (running → done with its card, or
/// failed). Drives the in-bubble tool chips and result cards.
typedef ToolStatusListener = void Function(ToolStatus status);

/// Executes assistant tools safely. This is the "server-side-like" gate:
///
/// 1. the tool must be in the registry built for THIS principal;
/// 2. permission is re-checked at execution time (the principal may have
///    changed — logout, user switch — since registration);
/// 3. arguments are validated against the schema;
/// 4. per-turn call cap, per-attempt timeout, retry for transient failures;
/// 5. list results are capped to [AssistantConfig.maxRows];
/// 6. every failure becomes a [ToolError] JSON object — never raw exception
///    text — so the model can explain it and nothing leaks.
///
/// Payloads are logged only in debug builds.
class ToolExecutor {
  ToolExecutor({
    required Map<String, AssistantTool> tools,
    required AssistantPrincipal Function() principal,
    required this.config,
    required String Function() languageCode,
    DateTime Function()? clock,
    this.onActivity,
    ClarificationTracker? clarifications,
  }) : _tools = tools,
       _principal = principal,
       _languageCode = languageCode,
       _clock = clock ?? DateTime.now,
       clarifications = clarifications ?? ClarificationTracker();

  final Map<String, AssistantTool> _tools;
  final AssistantPrincipal Function() _principal;
  final String Function() _languageCode;
  final DateTime Function() _clock;
  final AssistantConfig config;
  ToolActivityListener? onActivity;
  ToolStatusListener? onStatus;

  /// Called when the assistant asks the user something (ask_user, or a
  /// question derived from a missing / invalid / ambiguous value).
  QuestionListener? onQuestion;

  /// Pending request / last call / question state (shared with the engine).
  final ClarificationTracker clarifications;

  int _callsThisTurn = 0;

  /// Names of the tools registered for this executor.
  Iterable<String> get toolNames => _tools.keys;
  Iterable<AssistantTool> get tools => _tools.values;

  int get callsThisTurn => _callsThisTurn;

  /// Call at the start of every user message.
  void startTurn() => _callsThisTurn = 0;

  /// Runs [name] with model-provided [rawArgs]. Never throws.
  ///
  /// Defense in depth for missing / invalid / ambiguous values: the
  /// endpoint is NEVER called with a missing required argument; the model
  /// gets a structured `missing_parameters` / `invalid_arguments` /
  /// `ambiguous_match` / `not_found` error with localized hints, a derived
  /// [AssistantQuestion] (chips) is emitted, and the pending request is
  /// recorded in [clarifications]. These calls count toward the per-turn
  /// limit, and the same error twice in one message tells the model to stop
  /// calling tools (no loops).
  Future<Map<String, Object?>> execute(String name, Object? rawArgs) async {
    final tool = _tools[name];
    if (tool == null) {
      return _fail(name, const ToolError(ToolErrorCode.unknownTool));
    }
    if (_callsThisTurn >= config.maxToolCallsPerTurn) {
      return _fail(
        name,
        ToolError(
          ToolErrorCode.tooManyToolCalls,
          detail: 'limit ${config.maxToolCallsPerTurn} per message',
        ),
      );
    }
    _callsThisTurn++;

    final principal = _principal();
    if (!principal.allows(tool.access)) {
      return _fail(name, const ToolError(ToolErrorCode.permissionDenied));
    }

    final raw = rawArgs is Map
        ? Map<String, Object?>.from(rawArgs)
        : <String, Object?>{};

    final Map<String, Object?> args;
    try {
      args = ToolArgsValidator.validate(tool.parametersSchema, rawArgs);
    } on ToolError catch (e) {
      if (e.needsUserInput && name != AskUserTool.toolName) {
        return _needsInput(name, e, raw);
      }
      return _fail(name, e);
    }

    if (name == AskUserTool.toolName) return _ask(args);

    final ctx = ToolCallContext(
      principal: principal,
      maxRows: config.maxRows,
      languageCode: _languageCode(),
      now: _clock(),
    );

    onActivity?.call(name, true);
    onStatus?.call(ToolStatus(toolName: name, state: ToolRunState.running));
    var failed = true;
    try {
      var attempt = 0;
      while (true) {
        try {
          final result = await tool
              .run(args, ctx)
              .timeout(
                config.toolTimeout,
                onTimeout: () => throw const ToolError(ToolErrorCode.timeout),
              );
          final capped = capRows(result, config.maxRows);
          _debugLog('$name ok ${_debugPreview(capped)}');
          failed = false;
          onStatus?.call(
            ToolStatus(
              toolName: name,
              state: ToolRunState.done,
              result: present(tool, capped, ctx),
            ),
          );
          clarifications.recordSuccess(name, {
            for (final e in raw.entries)
              if (e.value != null) e.key: e.value,
          });
          final assumed = ToolParamCatalog.assumedDefaults(name, raw);
          return {
            'ok': true,
            ...capped,
            if (assumed.isNotEmpty) ...{
              'assumed_defaults': assumed,
              'assumed_note':
                  'These defaults were used because the user did not say '
                  'otherwise: mention them in one short phrase.',
            },
          };
        } on ToolError catch (e) {
          if (e.isTransient && attempt < config.toolRetries) {
            attempt++;
            continue;
          }
          if (e.needsUserInput) {
            failed = false;
            onStatus?.call(
              ToolStatus(toolName: name, state: ToolRunState.needsInput),
            );
            return _needsInput(name, e, raw);
          }
          return _fail(name, e);
        }
      }
    } catch (e) {
      // Unexpected bug in a tool: never leak its text to the model.
      _debugLog('$name crashed: $e');
      return _fail(name, const ToolError(ToolErrorCode.internal));
    } finally {
      if (failed) {
        onStatus?.call(ToolStatus(toolName: name, state: ToolRunState.failed));
      }
      onActivity?.call(name, false);
    }
  }

  /// The tool's own card, or the generic one if it has none / its mapper
  /// throws — a rendering problem must never fail the tool call.
  static AssistantUiResult present(
    AssistantTool tool,
    Map<String, Object?> result,
    ToolCallContext ctx,
  ) {
    try {
      return tool.present(result, ctx) ??
          GenericResultMapper.map(tool.name, result);
    } catch (e) {
      _debugLog('${tool.name} card mapping failed: ${e.runtimeType}');
      return GenericResultMapper.map(tool.name, result);
    }
  }

  Map<String, Object?> _fail(String name, ToolError e) {
    _debugLog('$name failed: $e');
    return e.toJson();
  }

  /// `ask_user`: show the question; never for secrets or for data this user
  /// may not access.
  Map<String, Object?> _ask(Map<String, Object?> args) {
    final q = AskUserTool.questionFrom(args);
    if (AskUserTool.asksForSecret(q.text)) {
      _debugLog('ask_user refused: secret');
      return {
        'ok': false,
        'error': 'not_allowed',
        'instruction':
            'Never ask the user for passwords, codes or any secret. Do not '
            'ask this question.',
      };
    }
    final target = q.toolName;
    if (target != null && !_tools.containsKey(target)) {
      return {
        'ok': false,
        'error': 'permission_denied',
        'instruction':
            'That information is not available to this user. Do not ask for '
            'it; say it is not available for their account.',
      };
    }
    final shown = clarifications.recordQuestion(q);
    onQuestion?.call(shown);
    return AskUserTool.shown();
  }

  /// A call that needs the user's input: structured error + hints, pending
  /// request, derived question (chips). The endpoint was not called (or, for
  /// lookups, only the lookup ran).
  Map<String, Object?> _needsInput(
    String name,
    ToolError e,
    Map<String, Object?> raw,
  ) {
    _debugLog('$name needs input: $e');
    final pending = clarifications.recordNeedsInput(name, e, raw);
    final exhausted = pending.failures > clarifications.maxClarifications;
    final repeats = clarifications.repeatCount(
      '$name|${e.code.name}|${e.parameter}|${e.missing.join(',')}',
    );
    final lang = _languageCode();
    final json = e.toJson();
    final hints = [
      for (final k in e.missing.isNotEmpty ? e.missing : [?e.parameter])
        ?ToolParamCatalog.forKey(name, k)?.hint(lang),
    ];
    if (hints.isNotEmpty) json['hints'] = hints;
    if (pending.known.isNotEmpty) json['known_arguments'] = pending.known;
    if (exhausted) {
      json['instruction'] =
          'The user has given an invalid value ${pending.failures} times. Do '
          'NOT ask again and do not call this tool again now. Say briefly that '
          'it is still not valid and offer to cancel or try something else.';
    } else if (repeats > 1) {
      json['instruction'] =
          'You already got this same error in this message. STOP calling '
          'tools now: ask the user (ask_user) for the missing value.';
    }
    final question = ClarificationTracker.questionFor(
      name,
      e,
      lang,
      offerCancel: exhausted,
    );
    onQuestion?.call(clarifications.recordQuestion(question));
    return json;
  }

  /// Truncates every top-level list to [maxRows] and records it, so even a
  /// buggy tool cannot dump a whole table into the model.
  static Map<String, Object?> capRows(
    Map<String, Object?> result,
    int maxRows,
  ) {
    final out = <String, Object?>{};
    for (final e in result.entries) {
      final v = e.value;
      if (v is List && v.length > maxRows) {
        out[e.key] = v.take(maxRows).toList();
        out['${e.key}_truncated'] = true;
        out['${e.key}_total_count'] = v.length;
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }

  static void _debugLog(String msg) {
    if (kDebugMode) developer.log(msg, name: 'ai_assistant.tools');
  }

  static String _debugPreview(Object o) {
    final s = o.toString();
    return s.length > 300 ? '${s.substring(0, 300)}…' : s;
  }
}
