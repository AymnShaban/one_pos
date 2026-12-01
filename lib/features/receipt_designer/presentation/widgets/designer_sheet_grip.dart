import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';

class DesignerSheetGrip extends StatelessWidget {
  const DesignerSheetGrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h, bottom: 6.h),
      child: Container(
        width: 44.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColors.grey.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
    );
  }
}
