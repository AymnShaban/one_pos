import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';

import '../../data/engine/answer_grounding.dart';
import '../../data/engine/assistant_engine.dart';
import '../../data/models/assistant_config.dart';
import '../../data/models/assistant_media.dart';
import '../../data/models/assistant_ui_result.dart';

enum AssistantActivity { idle, thinking, checkingData }

class AssistantMessageMeta {
  AssistantMessageMeta(this.time);

  final DateTime time;
  final List<ToolStatus> tools = [];
  AssistantFailureKind? failure;
  String? model;

  AssistantQuestion? question;

  bool unverified = false;

  static bool isPending(ToolStatus t) =>
      t.state == ToolRunState.running ||
      t.state == ToolRunState.awaitingConfirmation;

  bool get hasRunningTool => tools.any(isPending);

  List<AssistantUiResult> get cards => [
    for (final t in tools)
      if (t.state == ToolRunState.done && t.result != null) t.result!,
  ];

  bool get retryable =>
      failure != null &&
      failure != AssistantFailureKind.invalidInput &&
      failure != AssistantFailureKind.rateLimited;

  static ({String intro, String rest}) splitReply(String text, bool hasCards) {
    final cut = text.indexOf('\n');
    if (!hasCards || cut < 0) return (intro: text, rest: '');
    return (
      intro: text.substring(0, cut).trim(),
      rest: text.substring(cut).trim(),
    );
  }

  bool apply(AssistantEvent event) {
    switch (event) {
      case AssistantToolStatus(:final status):
        applyStatus(status);
      case AssistantQuestionAsked(:final question):
        this.question = question;
      case AssistantRetrying():
        tools.clear();
        question = null;
      case AssistantAnsweredBy(:final model):
        this.model = model;
        return false;
      default:
        return false;
    }
    return true;
  }

  bool settle(
    ChatMessage llm,
    String prompt,
    Iterable<AssistantMessageMeta> session,
    DateTime today,
  ) {
    final fallback = questionFallback(llm.text);
    if (fallback != null) llm.text = fallback;
    final text = llm.text ?? '';
    if (failure != null || question != null || text.trim().isEmpty) {
      return false;
    }
    final fetched = tools.any(
      (t) => t.state == ToolRunState.done && t.evidence != null,
    );
    final bad = AnswerGrounding.unverified(
      answer: text,
      evidence: [
        for (final m in session)
          for (final t in m.tools)
            if (t.evidence != null) t.evidence!,
      ],
      prompt: prompt,
      today: today,
    );
    if (!fetched && (bad.isNotEmpty || AnswerGrounding.promisesData(text))) {
      failure = AssistantFailureKind.ungrounded;
      return true;
    }
    unverified = bad.isNotEmpty;
    return false;
  }

  String? questionFallback(String? currentText) {
    final q = question;
    if (failure != null || q == null || q.text.isEmpty) return null;
    return (currentText ?? '').trim().isEmpty ? q.text : null;
  }

  void applyStatus(ToolStatus s) {
    final i = tools.lastIndexWhere(
      (t) => t.toolName == s.toolName && isPending(t),
    );
    if (s.state == ToolRunState.needsInput) {
      if (i >= 0) tools.removeAt(i);
      return;
    }
    if (s.state == ToolRunState.awaitingConfirmation) {
      tools.add(s);
      return;
    }
    if (s.state == ToolRunState.running &&
        (i < 0 || tools[i].state == ToolRunState.running)) {
      tools.add(s);
      return;
    }
    if (i >= 0) {
      tools[i] = s;
    } else {
      tools.add(s);
    }
  }
}

class AssistantInputGuard {
  const AssistantInputGuard._();

  static AssistantFailureKind? check(
    AssistantConfig config,
    String text,
    List<AssistantImage> images, {
    required DateTime? lastSentAt,
    required DateTime now,
  }) {
    if ((text.isEmpty && images.isEmpty) ||
        text.length > config.maxInputChars ||
        images.length > config.media.maxImagesPerMessage ||
        (images.isNotEmpty && !config.supportsMedia)) {
      return AssistantFailureKind.invalidInput;
    }
    if (lastSentAt != null &&
        now.difference(lastSentAt) < config.minIntervalBetweenMessages) {
      return AssistantFailureKind.rateLimited;
    }
    return null;
  }
}
