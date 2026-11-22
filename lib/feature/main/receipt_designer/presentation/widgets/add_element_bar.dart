import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// Pinned bottom bar holding the full-width "Add element" button. It sits below
/// the list (not over it), so it can never cover the last items.
class AddElementBar extends StatelessWidget {
  const AddElementBar({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: EdgeInsets.all(12.w),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SizedBox(
              height: 46.h,
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('add_element_button'),
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.backgroundColor2,
                  foregroundColor: AppColors.mainAppColor,
                  side: const BorderSide(color: AppColors.mainAppColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(Icons.add_rounded, size: 22.sp),
                label: Text(
                  'receipt_designer.add_element'.tr(),
                  style: AppTextTheme.body2Bold.copyWith(
                    color: AppColors.mainAppColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
