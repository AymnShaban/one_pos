import 'dart:convert';

import 'assistant_tool.dart';
import 'tool_parameters.dart';

/// How the UI offers answers to a question.
enum QuestionKind {
  /// Free text only (no chips).
  freeText,

  /// Chips from [AssistantQuestion.choices].
  choice,

  /// Period chips: Today / Yesterday / This week / This month / Custom.
  period,
}

/// One quick-reply chip. Either a translation key (fixed options) or a raw
/// label (lookup candidates, model-provided choices). Tapping sends the
/// visible label as the user's answer.
class QuickReply {
  const QuickReply.key(String this.labelKey, {this.detail}) : label = null;
  const QuickReply.text(String this.label, {this.detail}) : labelKey = null;

  final String? labelKey;
  final String? label;

  /// Small distinguishing detail (code, masked phone) shown under the label.
  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is QuickReply &&
      other.labelKey == labelKey &&
      other.label == label &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(labelKey, label, detail);

  @override
  String toString() => 'QuickReply(${labelKey ?? label})';
}

/// A question the assistant asks the user (rendered as a normal bubble plus
/// quick-reply chips under it).
class AssistantQuestion {
  const AssistantQuestion({
    required this.text,
    this.kind = QuestionKind.freeText,
    this.choices = const [],
    this.toolName,
    this.parameters = const [],
    this.offerCancel = false,
  });

  /// Fallback text when the model writes no text of its own.
  final String text;
  final QuestionKind kind;
  final List<QuickReply> choices;

  /// The tool / parameters the answer completes (if known).
  final String? toolName;
  final List<String> parameters;

  /// Too many invalid answers: show a Cancel chip.
  final bool offerCancel;

  AssistantQuestion copyWith({
    String? text,
    List<QuickReply>? choices,
    QuestionKind? kind,
    bool? offerCancel,
  }) => AssistantQuestion(
    text: text ?? this.text,
    kind: kind ?? this.kind,
    choices: choices ?? this.choices,
    toolName: toolName,
    parameters: parameters,
    offerCancel: offerCancel ?? this.offerCancel,
  );
}

/// The request the assistant is waiting to complete: the original tool, the
/// arguments already collected and what is still needed.
class PendingRequest {
  const PendingRequest({
    required this.toolName,
    this.known = const {},
    this.needed = const [],
    this.reason = 'missing',
    this.failures = 0,
  });

  final String toolName;
  final Map<String, Object?> known;
  final List<String> needed;

  /// missing | invalid | not_found | ambiguous | asked
  final String reason;

  /// Invalid / not-found answers so far for this request.
  final int failures;

  /// Model-facing summary injected in the system instruction every turn, so
  /// retry / fallback models / trimmed history never lose it.
  String describe({required int maxClarifications}) {
    final known = this.known.isEmpty ? 'none' : jsonEncode(this.known);
    final needed = this.needed.isEmpty ? 'the answer' : this.needed.join(', ');
    final exhausted = failures > maxClarifications;
    return 'PENDING REQUEST: you are waiting for $needed to call $toolName. '
        'Arguments already known: $known. '
        '${failures > 0 ? 'Invalid answers so far: $failures. ' : ''}'
        'If the user\'s latest message answers it, call $toolName NOW with the '
        'known arguments plus the answer; do not ask again for known values. '
        '${exhausted ? 'The user already failed $failures times: do not ask again; offer to cancel. ' : ''}'
        'If the user cancels ("cancel", "إلغاء", "خلاص", "annuler") or asks '
        'about something else, drop this request and follow the new one.';
  }

  @override
  String toString() =>
      'PendingRequest($toolName, known: $known, needed: $needed, $reason, failures: $failures)';
}

/// The last successful tool call (for follow-ups like "and yesterday?").
class LastToolCall {
  const LastToolCall(this.toolName, this.args);
  final String toolName;
  final Map<String, Object?> args;

  String describe() =>
      'LAST LOOKUP: $toolName with ${args.isEmpty ? '{}' : jsonEncode(args)}. '
      'For a short follow-up ("and yesterday?", "وامبارح؟", "same for branch '
      'X") call $toolName again with the same arguments, changing only what '
      'the user changed. Do not ask again for values you already have.';
}

/// Conversation clarification state, owned by the engine and shared with
/// the executor.
///
/// Per-attempt changes are staged and only COMMITTED when the turn succeeds,
/// so a retried / fallback attempt starts from the same committed state.
/// Rule: a pending request lives for exactly one question → answer exchange;
/// a completed turn that asks nothing new drops it (answered, cancelled or
/// topic changed).
class ClarificationTracker {
  ClarificationTracker({this.maxClarifications = 2});

  /// Invalid answers allowed before the assistant offers to cancel.
  final int maxClarifications;

  PendingRequest? _pending;
  LastToolCall? _lastCall;

  // staged (current attempt)
  PendingRequest? _stagedPending;
  bool _stagedTouched = false;
  LastToolCall? _stagedLast;
  AssistantQuestion? _question;
  final Map<String, int> _errorRepeats = {};

  PendingRequest? get pending => _pending;
  LastToolCall? get lastCall => _lastCall;

  /// The question asked in the current attempt (if any).
  AssistantQuestion? get question => _question;

  void beginAttempt() {
    _stagedPending = null;
    _stagedTouched = false;
    _stagedLast = null;
    _question = null;
    _errorRepeats.clear();
  }

  /// The attempt succeeded: make its state the conversation state.
  void commit() {
    _pending = _stagedTouched ? _stagedPending : null;
    if (_stagedLast != null) _lastCall = _stagedLast;
    beginAttempt();
  }

  /// "Clear chat".
  void clear() {
    _pending = null;
    _lastCall = null;
    beginAttempt();
  }

  /// How many times this exact error was returned in the current attempt
  /// (loop guard).
  int repeatCount(String signature) =>
      _errorRepeats[signature] = (_errorRepeats[signature] ?? 0) + 1;

  /// A tool call needs user input: stage the pending request and return it.
  PendingRequest recordNeedsInput(
    String tool,
    ToolError e,
    Map<String, Object?> rawArgs,
  ) {
    final base = _stagedPending ?? _pending;
    final sameTool = base?.toolName == tool;
    // Every invalid / not-found value counts, so the user is asked again at
    // most [maxClarifications] times. Missing values and ambiguous names (a
    // valid name with several matches) are not wrong answers.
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

  /// [tool] ran successfully with [args].
  void recordSuccess(String tool, Map<String, Object?> args) {
    _stagedLast = LastToolCall(tool, args);
    if ((_stagedPending ?? _pending)?.toolName == tool) {
      _stagedPending = null;
      _stagedTouched = true;
    }
  }

  /// A question is shown to the user. A later question in the same attempt
  /// replaces an earlier one; one without choices inherits the earlier
  /// choices (e.g. lookup candidates) when it is about the same thing.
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
    // Keep (or create) the pending request so the answer completes it.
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
      _stagedPending = _pending; // still waiting for the same request
    }
    _stagedTouched = true;
    return merged;
  }

  /// The question derived from a tool error (chips for enum / period /
  /// candidates), shown even if the model only writes text.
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

/// Called when the assistant asks the user something.
typedef QuestionListener = void Function(AssistantQuestion question);
