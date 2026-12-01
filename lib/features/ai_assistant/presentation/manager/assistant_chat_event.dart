part of 'assistant_chat_bloc.dart';

sealed class AssistantChatEvent {
  const AssistantChatEvent();
}

final class _AssistantProviderChanged extends AssistantChatEvent {
  const _AssistantProviderChanged();
}

final class AssistantMessageSent extends AssistantChatEvent {
  const AssistantMessageSent(this.text, {this.images = const []});

  final String text;
  final List<AssistantImage> images;
}

final class AssistantTranscriptionRequested extends AssistantChatEvent {
  const AssistantTranscriptionRequested({
    required this.audio,
    required this.mimeType,
    required this.completer,
  });

  final Uint8List audio;
  final String mimeType;
  final Completer<TranscriptionResult> completer;
}

final class AssistantStopRequested extends AssistantChatEvent {
  const AssistantStopRequested();
}

final class AssistantRetryRequested extends AssistantChatEvent {
  const AssistantRetryRequested();
}

final class AssistantChatCleared extends AssistantChatEvent {
  const AssistantChatCleared();
}
