import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.message,
    this.color = AppColors.brand,
    this.size = 36,
    this.padding = EdgeInsets.zero,
  });

  final String? message;
  final Color color;
  final double size;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size.w,
              height: size.w,
              child: CircularProgressIndicator(strokeWidth: 3, color: color),
            ),
            if (message != null) ...[
              SizedBox(height: 12.h),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
