import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'chat_ui_support.dart';

class UnverifiedNumbersNote extends StatelessWidget {
  const UnverifiedNumbersNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('ai_unverified_numbers'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.report_gmailerrorred_rounded,
            size: 16,
            color: AppColors.amber,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              ChatUi.tr('ai_assistant.unverified_numbers'),
              style: AppTextTheme.caption.copyWith(color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}
