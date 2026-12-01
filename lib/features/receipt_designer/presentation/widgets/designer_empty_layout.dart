import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class DesignerEmptyLayout extends StatelessWidget {
  const DesignerEmptyLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 48.sp,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 12.h),
          Text(
            'receipt_designer.empty_layout'.tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
