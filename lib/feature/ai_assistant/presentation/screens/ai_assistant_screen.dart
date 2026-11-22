import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../data/assistant_media_source.dart';
import '../../data/assistant_session_factory.dart';
import '../../domain/assistant_engine.dart';
import '../assistant_llm_provider.dart';
import '../assistant_suggestions.dart';
import '../cubit/assistant_chat_cubit.dart';
import '../widgets/chat/assistant_message_list.dart';
import '../widgets/chat/chat_chrome.dart';

/// The AI assistant chat (design: design/assistant_chat_*.png).
///
/// Data contract: flutter_ai_toolkit's [LlmProvider] / ChatMessage
/// ([AssistantLlmProvider]). Rendering is a custom view because the
/// installed LlmChatView (1.0.0) hard-codes LTR bubble sides and has no
/// timestamps, date chip, per-message cards or in-field stop button.
///
/// Phone: full screen. Tablet: centered, max 720 wide.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({
    super.key,
    required this.factory,
    this.available = true,
    this.media,
  });

  final AssistantSessionFactory factory;
  final bool available;

  /// Voice notes + image attachments (null hides those controls; the app
  /// passes the GetIt-registered source).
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
    AssistantFailureKind.unknown => 'ai_assistant.error_unknown',
  };

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  AssistantSession? _session;
  AssistantLlmProvider? _provider;
  AssistantChatCubit? _cubit;
  String _languageCode = 'ar';
  final DateTime _openedAt = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _languageCode = context.locale.languageCode;
    if (widget.available && _session == null) {
      final session = widget.factory.create(languageCode: () => _languageCode);
      final provider = AssistantLlmProvider(
        engine: session.engine,
        config: widget.factory.config,
        failureMessage: (k) => AiAssistantScreen.failureKey(k).tr(),
      );
      _session = session;
      _provider = provider;
      _cubit = AssistantChatCubit(provider);
    }
  }

  @override
  void dispose() {
    _cubit?.close();
    _provider?.dispose();
    super.dispose();
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.whiteColor,
        title: Text(
          'ai_assistant.clear_chat_title'.tr(),
          style: AppTextTheme.body1Bold.copyWith(color: AppColors.textDark),
        ),
        content: Text(
          'ai_assistant.clear_chat_msg'.tr(),
          style: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'ai_assistant.cancel'.tr(),
              style: AppTextTheme.body2Bold.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('ai_clear_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'ai_assistant.clear'.tr(),
              style: AppTextTheme.body2Bold.copyWith(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (ok == true) _cubit?.clearChat();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    final provider = _provider;
    if (cubit == null || provider == null) {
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
    final suggestions = AssistantSuggestions.forTools(_session!.toolNames);
    return BlocBuilder<AssistantChatCubit, AssistantChatState>(
      bloc: cubit,
      builder: (context, s) => Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AssistantHeader(
          onClear: s.hasMessages && !s.busy ? _confirmClear : null,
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
                    onRetry: cubit.retry,
                    onQuickReply: cubit.send,
                  ),
                ),
                SuggestionChips(
                  suggestions: suggestions,
                  enabled: !s.busy,
                  onTap: cubit.send,
                ),
                AssistantInputBar(
                  busy: s.busy,
                  maxLength: widget.factory.config.maxInputChars,
                  onSend: cubit.send,
                  onStop: cubit.stop,
                  media: widget.media,
                  mediaPolicy: widget.factory.config.media,
                  mediaSupported: provider.supportsMedia,
                  onSendWithImages: (text, images) =>
                      cubit.send(text, images: images),
                  onTranscribe: cubit.transcribe,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
