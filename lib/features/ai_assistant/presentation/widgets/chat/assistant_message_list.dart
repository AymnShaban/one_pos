import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../manager/assistant_llm_provider.dart';
import 'assistant_message_view.dart';
import 'chat_bubbles.dart';
import 'chat_ui_support.dart';
import 'quick_replies.dart';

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

  final ValueChanged<String>? onQuickReply;

  static const int _leadingItems = 2;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([provider, provider.activity]),
      builder: (context, _) {
        final history = provider.history.toList(growable: false);
        final busy = provider.isBusy;
        final question = onQuickReply == null ? null : provider.openQuestion;
        final count =
            _leadingItems + history.length + (question == null ? 0 : 1);
        return ListView.builder(
          key: const ValueKey('ai_messages'),
          reverse: true,
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
          itemCount: count,
          itemBuilder: (context, i) {
            final index = count - 1 - i;
            if (index == 0) return const ChatDateChip();
            if (index == 1) return WelcomeBubble(time: welcomeTime);
            final m = index - _leadingItems;
            if (m >= history.length) {
              return QuickReplyBar(question: question!, onSend: onQuickReply!);
            }
            final isLast = m == history.length - 1;
            return AssistantMessageView(
              message: history[m],
              meta: provider.metaOf(history[m]),
              running: isLast && busy,
              onRetry: isLast && !busy ? onRetry : null,
            );
          },
        );
      },
    );
  }
}

class WelcomeBubble extends StatelessWidget {
  const WelcomeBubble({super.key, required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return AssistantBubble(
      key: const ValueKey('ai_welcome'),
      time: time,
      children: [
        Text(
          ChatUi.tr('ai_assistant.welcome'),
          style: AppTextTheme.body2.copyWith(
            color: AppColors.textDark,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class ChatDateChip extends StatelessWidget {
  const ChatDateChip({super.key});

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
