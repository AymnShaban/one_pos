import 'dart:typed_data';

import 'assistant_media.dart';
import 'assistant_ui_result.dart';
import 'clarification.dart';

export 'clarification.dart' show AssistantQuestion, QuickReply, QuestionKind;

/// Why a turn failed — each maps to ONE localized, user-facing message.
enum AssistantFailureKind {
  /// No internet / host unreachable.
  offline,

  /// Firebase AI quota / rate limit exhausted (RESOURCE_EXHAUSTED).
  quota,

  /// API not enabled / permission denied by Firebase.
  notAuthorized,

  /// Firebase App Check could not produce (or the server rejected) a token —
  /// e.g. the debug token is not registered in the Firebase Console.
  appCheck,

  /// The configured Gemini model is unknown / not available for the project.
  modelUnavailable,

  /// Service temporarily unavailable (UNAVAILABLE / timeout).
  unavailable,

  /// The prompt or answer was blocked by safety filters.
  blocked,

  /// The model needed more steps than allowed for one message.
  tooManySteps,

  /// Input rejected locally (too long / empty).
  invalidInput,

  /// Sent again too quickly (client-side rate limit).
  rateLimited,

  /// Anything else.
  unknown,
}

/// Events emitted while answering one user message.
sealed class AssistantEvent {
  const AssistantEvent();
}

/// A piece of the answer text (append in order).
final class AssistantTextDelta extends AssistantEvent {
  const AssistantTextDelta(this.text);
  final String text;
}

/// A tool started ([running] = true) or finished.
final class AssistantToolActivity extends AssistantEvent {
  const AssistantToolActivity(this.toolName, {required this.running});
  final String toolName;
  final bool running;
}

/// A tool call's status changed (running → done with its card / failed).
final class AssistantToolStatus extends AssistantEvent {
  const AssistantToolStatus(this.status);
  final ToolStatus status;
}

/// The assistant asks the user something (missing / invalid / ambiguous
/// value). The chat shows it under the answer with quick-reply chips.
final class AssistantQuestionAsked extends AssistantEvent {
  const AssistantQuestionAsked(this.question);
  final AssistantQuestion question;
}

/// The engine is retrying the turn (overload) or switching to a fallback
/// model. Nothing from the failed attempt was shown, but any tool chips it
/// produced must be discarded.
final class AssistantRetrying extends AssistantEvent {
  const AssistantRetrying({required this.model, required this.attempt});
  final String model;
  final int attempt;
}

/// Which model produced the answer (diagnostics / live evaluation).
final class AssistantAnsweredBy extends AssistantEvent {
  const AssistantAnsweredBy(this.model, {required this.retries});
  final String model;
  final int retries;
}

/// The turn failed; no partial answer should be presented as complete.
final class AssistantFailed extends AssistantEvent {
  const AssistantFailed(this.kind);
  final AssistantFailureKind kind;
}

/// Result of [AssistantEngine.transcribe]: the text, or why it failed.
class TranscriptionResult {
  const TranscriptionResult.text(String this.text) : failure = null;
  const TranscriptionResult.failed(AssistantFailureKind this.failure)
    : text = null;

  final String? text;
  final AssistantFailureKind? failure;
}

/// Orchestrates model + tools for a chat session. Implementations keep the
/// session history in memory only (never persisted).
abstract interface class AssistantEngine {
  /// Answers [text] (+ optional [images], sent inline to the configured
  /// model). The stream ends after the final event; it emits
  /// [AssistantFailed] (instead of throwing) on failure.
  Stream<AssistantEvent> send(
    String text, {
    List<AssistantImage> images = const [],
  });

  /// Speech-to-text for a recorded voice note, by the SAME configured AI
  /// provider (no other speech service). Not part of the conversation
  /// history and no tools. Never throws.
  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  });

  /// Cancels the in-flight answer (aborts the HTTP request and tool loop).
  void cancel();

  /// Drops the conversation history.
  void clear();
}
