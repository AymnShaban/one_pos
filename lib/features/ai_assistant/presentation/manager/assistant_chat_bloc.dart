import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/engine/assistant_engine.dart';
import '../../data/models/assistant_media.dart';
import 'assistant_llm_provider.dart';

part 'assistant_chat_event.dart';
part 'assistant_chat_state.dart';

class AssistantChatBloc extends Bloc<AssistantChatEvent, AssistantChatState> {
  AssistantChatBloc(this.provider) : super(const AssistantChatState()) {
    on<_AssistantProviderChanged>(_onProviderChanged);
    on<AssistantMessageSent>(_onMessageSent);
    on<AssistantTranscriptionRequested>(_onTranscriptionRequested);
    on<AssistantStopRequested>(_onStopRequested);
    on<AssistantRetryRequested>(_onRetryRequested);
    on<AssistantChatCleared>(_onChatCleared);
    provider.activity.addListener(_notifyChanged);
    provider.addListener(_notifyChanged);
  }

  final AssistantLlmProvider provider;

  void _notifyChanged() {
    if (isClosed) return;
    add(const _AssistantProviderChanged());
  }

  void _onProviderChanged(
    _AssistantProviderChanged event,
    Emitter<AssistantChatState> emit,
  ) {
    final activity = provider.activity.value;
    emit(
      AssistantChatState(
        activity: activity,
        failure: activity == AssistantActivity.idle
            ? provider.lastFailure
            : null,
        hasMessages: provider.history.isNotEmpty,
        question: provider.openQuestion,
      ),
    );
  }

  void _onMessageSent(
    AssistantMessageSent event,
    Emitter<AssistantChatState> emit,
  ) => provider.send(event.text, images: event.images);

  Future<void> _onTranscriptionRequested(
    AssistantTranscriptionRequested event,
    Emitter<AssistantChatState> emit,
  ) async {
    try {
      final result = await provider.transcribe(
        event.audio,
        mimeType: event.mimeType,
      );
      if (!event.completer.isCompleted) event.completer.complete(result);
    } catch (error, stackTrace) {
      if (!event.completer.isCompleted) {
        event.completer.completeError(error, stackTrace);
      }
    }
  }

  void _onStopRequested(
    AssistantStopRequested event,
    Emitter<AssistantChatState> emit,
  ) => provider.stop();

  Future<void> _onRetryRequested(
    AssistantRetryRequested event,
    Emitter<AssistantChatState> emit,
  ) => provider.retry();

  void _onChatCleared(
    AssistantChatCleared event,
    Emitter<AssistantChatState> emit,
  ) => provider.clear();

  @override
  Future<void> close() {
    provider.activity.removeListener(_notifyChanged);
    provider.removeListener(_notifyChanged);
    return super.close();
  }
}
