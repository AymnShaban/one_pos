import 'dart:async';

import '../tools/ask_user_tool.dart';
import '../models/assistant_config.dart';
import 'assistant_actions.dart';
import 'assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'clarification.dart';
import 'tool_executor_support.dart';
import 'tool_args_validator.dart';
import '../models/tool_parameters.dart';

typedef ToolActivityListener = void Function(String toolName, bool running);

typedef ToolStatusListener = void Function(ToolStatus status);

class ToolExecutor {
  ToolExecutor({
    required Map<String, AssistantTool> tools,
    required AssistantPrincipal Function() principal,
    required this.config,
    required String Function() languageCode,
    DateTime Function()? clock,
    this.onActivity,
    ClarificationTracker? clarifications,
    this.actions,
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

  QuestionListener? onQuestion;

  AssistantActionPort? actions;

  final ClarificationTracker clarifications;

  int _callsThisTurn = 0;
  int _inFlight = 0;

  bool get isBusy => _inFlight > 0;

  Iterable<String> get toolNames => _tools.keys;
  Iterable<AssistantTool> get tools => _tools.values;

  int get callsThisTurn => _callsThisTurn;

  void startTurn() => _callsThisTurn = 0;

  Future<Map<String, Object?>> execute(String name, Object? rawArgs) async {
    _inFlight++;
    try {
      return await _execute(name, rawArgs);
    } finally {
      _inFlight--;
    }
  }

  Future<Map<String, Object?>> _execute(String name, Object? rawArgs) async {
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
      actions: actions,
    );

    if (tool is ConfirmableTool) {
      final refused = await _confirm(name, tool as ConfirmableTool, args);
      if (refused != null) return refused;
    }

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
                tool is ConfirmableTool
                    ? config.toolTimeout * 3
                    : config.toolTimeout,
                onTimeout: () => throw const ToolError(ToolErrorCode.timeout),
              );
          final capped = ToolExecutorSupport.capRows(result, config.maxRows);
          ToolExecutorSupport.log(
            '$name ok ${ToolExecutorSupport.preview(capped)}',
          );
          failed = false;
          onStatus?.call(
            ToolStatus(
              toolName: name,
              state: ToolRunState.done,
              result: ToolExecutorSupport.present(tool, capped, ctx),
              evidence: ToolExecutorSupport.evidence(capped),
            ),
          );
          clarifications.recordSuccess(name, {
            for (final e in raw.entries)
              if (e.value != null) e.key: e.value,
          });
          return ToolExecutorSupport.success(
            capped,
            ToolParamCatalog.assumedDefaults(name, raw),
          );
        } on ToolError catch (e) {
          if (e.isTransient &&
              attempt < config.toolRetries &&
              tool is! AppActionTool) {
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
      ToolExecutorSupport.log('$name crashed: $e');
      return _fail(name, const ToolError(ToolErrorCode.internal));
    } finally {
      if (failed) {
        onStatus?.call(ToolStatus(toolName: name, state: ToolRunState.failed));
      }
      onActivity?.call(name, false);
    }
  }

  Future<Map<String, Object?>?> _confirm(
    String name,
    ConfirmableTool tool,
    Map<String, Object?> args,
  ) async {
    final port = actions;
    if (port == null) {
      return _fail(name, const ToolError(ToolErrorCode.actionUnavailable));
    }
    onStatus?.call(
      ToolStatus(toolName: name, state: ToolRunState.awaitingConfirmation),
    );
    if (await ToolExecutorSupport.confirm(port, tool.confirmationFor(args))) {
      return null;
    }
    onStatus?.call(ToolStatus(toolName: name, state: ToolRunState.cancelled));
    return _fail(name, const ToolError(ToolErrorCode.cancelledByUser));
  }

  Map<String, Object?> _fail(String name, ToolError e) {
    ToolExecutorSupport.log('$name failed: $e');
    return e.toJson();
  }

  Map<String, Object?> _ask(Map<String, Object?> args) {
    final q = AskUserTool.questionFrom(args);
    if (AskUserTool.asksForSecret(q.text)) {
      ToolExecutorSupport.log('ask_user refused: secret');
      return ToolExecutorSupport.secretRefusal;
    }
    final target = q.toolName;
    if (target != null && !_tools.containsKey(target)) {
      return ToolExecutorSupport.unavailableTarget;
    }
    final shown = clarifications.recordQuestion(q);
    onQuestion?.call(shown);
    return AskUserTool.shown();
  }

  Map<String, Object?> _needsInput(
    String name,
    ToolError e,
    Map<String, Object?> raw,
  ) {
    ToolExecutorSupport.log('$name needs input: $e');
    final pending = clarifications.recordNeedsInput(name, e, raw);
    final exhausted = pending.failures > clarifications.maxClarifications;
    final repeats = clarifications.repeatCount(
      '$name|${e.code.name}|${e.parameter}|${e.missing.join(',')}',
    );
    final lang = _languageCode();
    final json = ToolExecutorSupport.needsInput(
      tool: name,
      error: e,
      pending: pending,
      exhausted: exhausted,
      repeats: repeats,
      languageCode: lang,
    );
    final question = ClarificationTracker.questionFor(
      name,
      e,
      lang,
      offerCancel: exhausted,
    );
    onQuestion?.call(clarifications.recordQuestion(question));
    return json;
  }
}
