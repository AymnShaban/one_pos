import 'dart:typed_data';

import '../models/assistant_media.dart';
import '../models/assistant_ui_result.dart';
import 'clarification.dart';

export 'clarification.dart' show AssistantQuestion, QuickReply, QuestionKind;

enum AssistantFailureKind {
  offline,

  quota,

  notAuthorized,

  appCheck,

  modelUnavailable,

  unavailable,

  blocked,

  tooManySteps,

  invalidInput,

  rateLimited,

  ungrounded,

  unknown,
}

sealed class AssistantEvent {
  const AssistantEvent();
}

final class AssistantTextDelta extends AssistantEvent {
  const AssistantTextDelta(this.text);
  final String text;
}

final class AssistantToolActivity extends AssistantEvent {
  const AssistantToolActivity(this.toolName, {required this.running});
  final String toolName;
  final bool running;
}

final class AssistantToolStatus extends AssistantEvent {
  const AssistantToolStatus(this.status);
  final ToolStatus status;
}

final class AssistantQuestionAsked extends AssistantEvent {
  const AssistantQuestionAsked(this.question);
  final AssistantQuestion question;
}

final class AssistantRetrying extends AssistantEvent {
  const AssistantRetrying({required this.model, required this.attempt});
  final String model;
  final int attempt;
}

final class AssistantAnsweredBy extends AssistantEvent {
  const AssistantAnsweredBy(this.model, {required this.retries});
  final String model;
  final int retries;
}

final class AssistantFailed extends AssistantEvent {
  const AssistantFailed(this.kind);
  final AssistantFailureKind kind;
}

class TranscriptionResult {
  const TranscriptionResult.text(String this.text) : failure = null;
  const TranscriptionResult.failed(AssistantFailureKind this.failure)
    : text = null;

  final String? text;
  final AssistantFailureKind? failure;
}

abstract interface class AssistantEngine {
  Stream<AssistantEvent> send(
    String text, {
    List<AssistantImage> images = const [],
  });

  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  });

  void cancel();

  void clear();
}
