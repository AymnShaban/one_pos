import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class FaqEmptyResults extends StatelessWidget {
  const FaqEmptyResults({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 40.sp,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 12.h),
          Text(
            trimmed.isEmpty
                ? 'faq.empty_category'.tr()
                : 'faq.empty_results'.tr(args: [trimmed]),
            textAlign: TextAlign.center,
            style: AppTextTheme.body2Bold.copyWith(color: AppColors.textDark),
          ),
          SizedBox(height: 6.h),
          Text(
            'faq.empty_hint'.tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
