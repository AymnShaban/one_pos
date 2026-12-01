import 'assistant_question.dart';
import 'assistant_tool.dart';
import 'pending_request.dart';
import '../models/tool_parameters.dart';

export 'assistant_question.dart';
export 'pending_request.dart';

class ClarificationTracker {
  ClarificationTracker({this.maxClarifications = 2});

  final int maxClarifications;

  PendingRequest? _pending;
  LastToolCall? _lastCall;

  PendingRequest? _stagedPending;
  bool _stagedTouched = false;
  LastToolCall? _stagedLast;
  AssistantQuestion? _question;
  final Map<String, int> _errorRepeats = {};

  PendingRequest? get pending => _pending;
  LastToolCall? get lastCall => _lastCall;

  AssistantQuestion? get question => _question;

  void beginAttempt() {
    _stagedPending = null;
    _stagedTouched = false;
    _stagedLast = null;
    _question = null;
    _errorRepeats.clear();
  }

  void commit() {
    _pending = _stagedTouched ? _stagedPending : null;
    if (_stagedLast != null) _lastCall = _stagedLast;
    beginAttempt();
  }

  void clear() {
    _pending = null;
    _lastCall = null;
    beginAttempt();
  }

  int repeatCount(String signature) =>
      _errorRepeats[signature] = (_errorRepeats[signature] ?? 0) + 1;

  PendingRequest recordNeedsInput(
    String tool,
    ToolError e,
    Map<String, Object?> rawArgs,
  ) {
    final base = _stagedPending ?? _pending;
    final sameTool = base?.toolName == tool;
    final isBadAnswer =
        e.code != ToolErrorCode.missingParameters &&
        e.code != ToolErrorCode.ambiguousMatch;
    final failures = (sameTool ? base!.failures : 0) + (isBadAnswer ? 1 : 0);
    final known = <String, Object?>{
      if (sameTool) ...base!.known,
      for (final entry in rawArgs.entries)
        if (entry.value != null && entry.key != e.parameter)
          entry.key: entry.value,
      ...e.known,
    };
    final needed = e.missing.isNotEmpty
        ? e.missing
        : [if (e.parameter != null) e.parameter!];
    final p = PendingRequest(
      toolName: tool,
      known: known..removeWhere((k, _) => needed.contains(k)),
      needed: needed,
      reason: switch (e.code) {
        ToolErrorCode.missingParameters => 'missing',
        ToolErrorCode.ambiguousMatch => 'ambiguous',
        ToolErrorCode.notFound => 'not_found',
        _ => 'invalid',
      },
      failures: failures,
    );
    _stagedPending = p;
    _stagedTouched = true;
    return p;
  }

  void recordSuccess(String tool, Map<String, Object?> args) {
    _stagedLast = LastToolCall(tool, args);
    if ((_stagedPending ?? _pending)?.toolName == tool) {
      _stagedPending = null;
      _stagedTouched = true;
    }
  }

  AssistantQuestion recordQuestion(AssistantQuestion q) {
    final prev = _question;
    var merged = q;
    if (prev != null &&
        q.choices.isEmpty &&
        q.kind == QuestionKind.freeText &&
        prev.kind != QuestionKind.freeText) {
      merged = q.copyWith(
        kind: prev.kind,
        choices: prev.choices,
        offerCancel: prev.offerCancel || q.offerCancel,
      );
    }
    _question = merged;
    if (_stagedPending == null && merged.toolName != null) {
      final base = _pending?.toolName == merged.toolName ? _pending : null;
      _stagedPending = PendingRequest(
        toolName: merged.toolName!,
        known: base?.known ?? const {},
        needed: merged.parameters,
        reason: 'asked',
        failures: base?.failures ?? 0,
      );
    } else if (_stagedPending == null && _pending != null) {
      _stagedPending = _pending;
    }
    _stagedTouched = true;
    return merged;
  }

  static AssistantQuestion questionFor(
    String tool,
    ToolError e,
    String languageCode, {
    required bool offerCancel,
  }) {
    final specs = [
      for (final k in e.missing.isNotEmpty ? e.missing : [e.parameter ?? ''])
        ?ToolParamCatalog.forKey(tool, k),
    ];
    final text = specs.isEmpty
        ? ''
        : specs.map((s) => pickLang(s.question, languageCode)).join(' ');
    if (e.code == ToolErrorCode.ambiguousMatch) {
      return AssistantQuestion(
        text: text,
        kind: QuestionKind.choice,
        choices: [
          for (final c in e.candidates)
            QuickReply.text(c.label, detail: c.detail),
        ],
        toolName: tool,
        parameters: [?e.parameter],
        offerCancel: offerCancel,
      );
    }
    final single = specs.length == 1 ? specs.single : null;
    final kind = single?.kind == ParamKind.period
        ? QuestionKind.period
        : single != null && single.options.isNotEmpty
        ? QuestionKind.choice
        : QuestionKind.freeText;
    return AssistantQuestion(
      text: text,
      kind: kind,
      choices: [
        if (kind == QuestionKind.choice)
          for (final o in single!.options) QuickReply.key(o.labelKey),
      ],
      toolName: tool,
      parameters: [for (final s in specs) s.name],
      offerCancel: offerCancel,
    );
  }
}
