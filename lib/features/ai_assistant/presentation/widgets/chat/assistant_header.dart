import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'chat_ui_support.dart';
import 'assistant_avatar.dart';

class AssistantHeader extends StatelessWidget implements PreferredSizeWidget {
  const AssistantHeader({super.key, required this.onClear});

  final VoidCallback? onClear;

  static const double height = 72;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: height,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          padding: EdgeInsetsDirectional.only(start: 4.w, end: 8.w),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('ai_back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                color: AppColors.mainAppColor,
              ),
              const AssistantAvatar(size: 44),
              SizedBox(width: 10.w),
              const Expanded(child: AssistantHeaderTitle()),
              IconButton(
                key: const ValueKey('ai_clear_chat'),
                tooltip: ChatUi.tr('ai_assistant.clear_chat'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onClear,
                icon: const Icon(Icons.cleaning_services_outlined),
                color: AppColors.textMuted,
                disabledColor: AppColors.line,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssistantHeaderTitle extends StatelessWidget {
  const AssistantHeaderTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ChatUi.tr('ai_assistant.title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.body1Bold.copyWith(color: AppColors.textDark),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                ChatUi.tr('ai_assistant.subtitle_ready'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
