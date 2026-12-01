part of 'assistant_chat_bloc.dart';

class AssistantChatState {
  const AssistantChatState({
    this.activity = AssistantActivity.idle,
    this.failure,
    this.hasMessages = false,
    this.question,
  });

  final AssistantActivity activity;

  final AssistantFailureKind? failure;

  final bool hasMessages;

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
