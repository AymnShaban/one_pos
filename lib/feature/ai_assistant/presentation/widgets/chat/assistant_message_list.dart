import 'package:flutter/material.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../domain/assistant_ui_result.dart';
import '../../assistant_llm_provider.dart';
import 'chat_ui_support.dart';
import 'message_widgets.dart';
import 'quick_replies.dart';
import 'result_cards.dart';

/// The conversation, rendered from the toolkit [ChatMessage] history plus
/// the provider's per-message metadata (tool chips, cards, time, failure).
/// Reversed so it stays anchored at the bottom like a chat.
class AssistantMessageList extends StatelessWidget {
  const AssistantMessageList({
    super.key,
    required this.provider,
    required this.welcomeTime,
    required this.onRetry,
    this.onQuickReply,
  });

  final AssistantLlmProvider provider;
  final DateTime welcomeTime;
  final VoidCallback onRetry;

  /// Sends a quick-reply chip as the user's answer (null hides the chips).
  final ValueChanged<String>? onQuickReply;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([provider, provider.activity]),
      builder: (context, _) {
        final history = provider.history.toList();
        final busy = provider.isBusy;
        final items = <Widget>[
          const _DateChip(),
          AssistantBubble(
            key: const ValueKey('ai_welcome'),
            time: welcomeTime,
            children: [
              Text(
                ChatUi.tr('ai_assistant.welcome'),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.textDark,
                  height: 1.6,
                ),
              ),
            ],
          ),
          for (var i = 0; i < history.length; i++)
            _message(history[i], isLast: i == history.length - 1, busy: busy),
          // The unanswered question's chips, under the last bubble only.
          if (onQuickReply != null && provider.openQuestion != null)
            QuickReplyBar(
              question: provider.openQuestion!,
              onSend: onQuickReply!,
            ),
        ];
        return ListView(
          key: const ValueKey('ai_messages'),
          reverse: true,
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
          children: items.reversed.toList(),
        );
      },
    );
  }

  Widget _message(ChatMessage m, {required bool isLast, required bool busy}) {
    final meta = provider.metaOf(m);
    if (m.origin.isUser) {
      return UserBubble(
        text: AssistantLlmProvider.visibleText(m),
        time: meta.time,
        images: AssistantLlmProvider.imagesOf(m.attachments),
      );
    }
    final running = isLast && busy;
    final text = (m.text ?? '').trim();
    final cards = [
      for (final t in meta.tools)
        if (t.state == ToolRunState.done && t.result != null) t.result!,
    ];
    final children = <Widget>[
      for (final t in meta.tools)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ToolStatusChip(status: t),
        ),
    ];
    if (meta.failure != null) {
      children.add(
        AssistantErrorContent(
          message: text,
          onRetry: isLast && !busy && _retryable(meta) ? onRetry : null,
        ),
      );
    } else {
      // Intro paragraph, then the cards (exact figures), then the rest.
      final cut = text.indexOf('\n');
      final intro = cards.isEmpty || cut < 0
          ? text
          : text.substring(0, cut).trim();
      final rest = cards.isEmpty || cut < 0 ? '' : text.substring(cut).trim();
      if (intro.isNotEmpty) children.add(AssistantMarkdown(intro));
      for (final c in cards) {
        children.add(AssistantResultCard(result: c));
      }
      if (rest.isNotEmpty) children.add(AssistantMarkdown(rest));
      if (running) children.add(const TypingDots());
    }
    if (children.isEmpty) children.add(const TypingDots());
    return AssistantBubble(
      time: running ? null : meta.time,
      children: children,
    );
  }

  static bool _retryable(AssistantMessageMeta meta) =>
      meta.failure != null &&
      meta.failure!.name != 'invalidInput' &&
      meta.failure!.name != 'rateLimited';
}

class _DateChip extends StatelessWidget {
  const _DateChip();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: EdgeInsets.symmetric(vertical: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        ChatUi.tr('ai_assistant.today'),
        style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
      ),
    ),
  );
}
