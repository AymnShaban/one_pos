import 'package:flutter_bloc/flutter_bloc.dart';

import 'dart:typed_data';

import '../../domain/assistant_engine.dart';
import '../../domain/assistant_media.dart';
import '../assistant_llm_provider.dart';

class AssistantChatState {
  const AssistantChatState({
    this.activity = AssistantActivity.idle,
    this.failure,
    this.hasMessages = false,
    this.question,
  });

  final AssistantActivity activity;

  /// Failure of the last turn (shown with a retry action), or null.
  final AssistantFailureKind? failure;

  final bool hasMessages;

  /// The assistant's unanswered question (quick replies), or null. The
  /// request it completes lives in the engine (ClarificationTracker) and is
  /// cleared on completion, cancel, topic change and "clear chat".
  final AssistantQuestion? question;

  bool get busy => activity != AssistantActivity.idle;
  bool get canRetry => failure != null && !busy;

  @override
  bool operator ==(Object other) =>
      other is AssistantChatState &&
      other.activity == activity &&
      other.failure == failure &&
      other.hasMessages == hasMessages &&
      identical(other.question, question);

  @override
  int get hashCode => Object.hash(activity, failure, hasMessages, question);
}

/// Screen-level state (status line, error banner, clear/retry) mirrored from
/// the [AssistantLlmProvider] that flutter_ai_toolkit drives.
class AssistantChatCubit extends Cubit<AssistantChatState> {
  AssistantChatCubit(this.provider) : super(const AssistantChatState()) {
    provider.activity.addListener(_sync);
    provider.addListener(_sync);
  }

  final AssistantLlmProvider provider;

  void _sync() {
    if (isClosed) return;
    emit(
      AssistantChatState(
        activity: provider.activity.value,
        failure: provider.activity.value == AssistantActivity.idle
            ? provider.lastFailure
            : null,
        hasMessages: provider.history.isNotEmpty,
        question: provider.openQuestion,
      ),
    );
  }

  /// Sends a user message (ignored while a turn is running). Also used by
  /// the quick-reply chips: a chip's label is sent as the user's answer.
  void send(String text, {List<AssistantImage> images = const []}) =>
      provider.send(text, images: images);

  /// Voice note → text (put in the input field, never sent automatically).
  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  }) => provider.transcribe(audio, mimeType: mimeType);

  /// Stop button.
  void stop() => provider.stop();

  /// Retry the failed turn (replaces it; the user message is not duplicated).
  Future<void> retry() => provider.retry();

  void clearChat() => provider.clear();

  @override
  Future<void> close() {
    provider.activity.removeListener(_sync);
    provider.removeListener(_sync);
    return super.close();
  }
}
