import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

class ClearChatDialog extends StatelessWidget {
  const ClearChatDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const ClearChatDialog(),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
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
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'ai_assistant.cancel'.tr(),
            style: AppTextTheme.body2Bold.copyWith(color: AppColors.textMuted),
          ),
        ),
        TextButton(
          key: const ValueKey('ai_clear_confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            'ai_assistant.clear'.tr(),
            style: AppTextTheme.body2Bold.copyWith(color: AppColors.red),
          ),
        ),
      ],
    );
  }
}
