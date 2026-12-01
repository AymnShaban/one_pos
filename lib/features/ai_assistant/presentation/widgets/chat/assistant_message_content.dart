import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../assistant_chat_style.dart';
import 'chat_ui_support.dart';

class AssistantMarkdown extends StatelessWidget {
  const AssistantMarkdown(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => MarkdownBody(
    data: text,
    styleSheet: AssistantChatStyle.markdown(),
    softLineBreak: true,
  );
}

class AssistantErrorContent extends StatelessWidget {
  const AssistantErrorContent({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('ai_error_banner'),
    padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 6.w, 8.h),
    decoration: BoxDecoration(
      color: AppColors.redBg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: AppColors.red, size: 20),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            message,
            style: AppTextTheme.caption.copyWith(color: AppColors.red),
          ),
        ),
        if (onRetry != null)
          TextButton.icon(
            key: const ValueKey('ai_retry'),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: AppColors.red,
            ),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(
              ChatUi.tr('ai_assistant.retry'),
              style: AppTextTheme.captionBold.copyWith(color: AppColors.red),
            ),
          ),
      ],
    ),
  );
}
