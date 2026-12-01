import 'dart:async';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../data/datasources/assistant_media_source.dart';
import '../../data/engine/assistant_engine.dart';
import '../../data/engine/assistant_session_factory.dart';
import '../../data/models/assistant_media.dart';
import '../manager/assistant_app_actions.dart';
import '../manager/assistant_chat_bloc.dart';
import '../manager/assistant_llm_provider.dart';
import '../widgets/assistant_suggestions.dart';
import '../widgets/chat/assistant_message_list.dart';
import '../widgets/chat/chat_chrome.dart';
import '../widgets/chat/clear_chat_dialog.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({
    super.key,
    required this.factory,
    this.available = true,
    this.media,
    this.targets,
  });

  final AssistantNavigationTargets? targets;

  final AssistantSessionFactory factory;
  final bool available;

  final AssistantMediaSource? media;

  static const double maxContentWidth = 720;

  static String failureKey(AssistantFailureKind k) => switch (k) {
    AssistantFailureKind.offline => 'ai_assistant.error_offline',
    AssistantFailureKind.quota => 'ai_assistant.error_quota',
    AssistantFailureKind.notAuthorized => 'ai_assistant.error_not_authorized',
    AssistantFailureKind.appCheck => 'ai_assistant.error_app_check',
    AssistantFailureKind.modelUnavailable =>
      'ai_assistant.error_model_unavailable',
    AssistantFailureKind.unavailable => 'ai_assistant.error_unavailable',
    AssistantFailureKind.blocked => 'ai_assistant.error_blocked',
    AssistantFailureKind.tooManySteps => 'ai_assistant.error_too_many_steps',
    AssistantFailureKind.invalidInput => 'ai_assistant.error_invalid_input',
    AssistantFailureKind.rateLimited => 'ai_assistant.error_rate_limited',
    AssistantFailureKind.ungrounded => 'ai_assistant.error_ungrounded',
    AssistantFailureKind.unknown => 'ai_assistant.error_unknown',
  };

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  AssistantSession? _session;
  AssistantLlmProvider? _provider;
  AssistantChatBloc? _bloc;
  List<AssistantSuggestion> _suggestions = const [];
  String _languageCode = 'ar';
  final DateTime _openedAt = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _languageCode = context.locale.languageCode;
    if (widget.available && _session == null) {
      final targets = widget.targets;
      final session = widget.factory.create(
        languageCode: () => _languageCode,
        actions: targets == null
            ? null
            : AssistantAppActions(
                context: () => mounted ? context : null,
                targets: targets,
              ),
      );
      final provider = AssistantLlmProvider(
        engine: session.engine,
        config: widget.factory.config,
        failureMessage: (k) => AiAssistantScreen.failureKey(k).tr(),
      );
      _session = session;
      _provider = provider;
      _suggestions = AssistantSuggestions.forTools(session.toolNames);
      _bloc = AssistantChatBloc(provider);
    }
  }

  @override
  void dispose() {
    _bloc?.close();
    _provider?.dispose();
    super.dispose();
  }

  Future<void> _confirmClear() async {
    if (await ClearChatDialog.show(context)) {
      _bloc?.add(const AssistantChatCleared());
    }
  }

  void _send(String text) => _bloc?.add(AssistantMessageSent(text));

  void _sendWithImages(String text, List<AssistantImage> images) =>
      _bloc?.add(AssistantMessageSent(text, images: images));

  void _stop() => _bloc?.add(const AssistantStopRequested());

  void _retry() => _bloc?.add(const AssistantRetryRequested());

  Future<TranscriptionResult> _transcribe(
    Uint8List audio, {
    required String mimeType,
  }) {
    final completer = Completer<TranscriptionResult>();
    _bloc!.add(
      AssistantTranscriptionRequested(
        audio: audio,
        mimeType: mimeType,
        completer: completer,
      ),
    );
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _bloc;
    final provider = _provider;
    if (bloc == null || provider == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const AssistantHeader(onClear: null),
        body: AppEmptyView(
          key: const ValueKey('ai_not_available'),
          title: 'ai_assistant.not_available'.tr(),
          icon: Icons.cloud_off_outlined,
        ),
      );
    }
    final config = widget.factory.config;
    return BlocProvider<AssistantChatBloc>.value(
      value: bloc,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(AssistantHeader.height),
          child: BlocSelector<AssistantChatBloc, AssistantChatState, bool>(
            selector: (s) => s.hasMessages && !s.busy,
            builder: (context, canClear) =>
                AssistantHeader(onClear: canClear ? _confirmClear : null),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AiAssistantScreen.maxContentWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: AssistantMessageList(
                    provider: provider,
                    welcomeTime: _openedAt,
                    onRetry: _retry,
                    onQuickReply: _send,
                  ),
                ),
                BlocSelector<AssistantChatBloc, AssistantChatState, bool>(
                  selector: (s) => s.busy,
                  builder: (context, busy) => SuggestionChips(
                    suggestions: _suggestions,
                    enabled: !busy,
                    onTap: _send,
                  ),
                ),
                BlocSelector<AssistantChatBloc, AssistantChatState, bool>(
                  selector: (s) => s.busy,
                  builder: (context, busy) => AssistantInputBar(
                    busy: busy,
                    maxLength: config.maxInputChars,
                    onSend: _send,
                    onStop: _stop,
                    media: widget.media,
                    mediaPolicy: config.media,
                    mediaSupported: provider.supportsMedia,
                    onSendWithImages: _sendWithImages,
                    onTranscribe: _transcribe,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
