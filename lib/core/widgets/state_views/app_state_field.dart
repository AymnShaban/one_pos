import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';

class AppLoadingField extends StatelessWidget {
  const AppLoadingField({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return _StateFieldFrame(
      borderColor: AppColors.line,
      children: [
        SizedBox(
          height: 20.w,
          width: 20.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.blue,
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          message ?? 'loading'.tr(),
          style: TextStyle(fontSize: 14.sp, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class AppErrorField extends StatelessWidget {
  const AppErrorField({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateFieldFrame(
      borderColor: AppColors.red,
      children: [
        Icon(Icons.error_outline, color: AppColors.red, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            message,
            style: TextStyle(fontSize: 14.sp, color: AppColors.red),
          ),
        ),
        if (onRetry != null)
          TextButton(
            onPressed: onRetry,
            child: Text(
              'retry'.tr(),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.blue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _StateFieldFrame extends StatelessWidget {
  const _StateFieldFrame({required this.borderColor, required this.children});

  final Color borderColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: borderColor),
      ),
      child: Row(children: children),
    );
  }
}
