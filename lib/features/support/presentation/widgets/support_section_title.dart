import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class SupportSectionTitle extends StatelessWidget {
  const SupportSectionTitle({super.key, required this.text, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, left: 4.w, right: 4.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextTheme.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          if (hint != null)
            Text(
              hint,
              style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }
}
