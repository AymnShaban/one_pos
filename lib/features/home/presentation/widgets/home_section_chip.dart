import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';

abstract final class HomeSectionPalette {
  static const Color chipBg = Color(0xFFEEF1FB);
  static const Color amberText = Color(0xFF9A6A00);
  static const Color divider = Color(0xFFEDF0F6);
  static const Color lowStockAccent = AppColors.red;
  static const Color dailyAccent = AppColors.green;
}

class HomeSectionChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final FontWeight fontWeight;
  final VoidCallback? onTap;

  const HomeSectionChip({
    super.key,
    required this.label,
    this.background = HomeSectionPalette.chipBg,
    this.foreground = AppColors.textMuted,
    this.fontWeight = FontWeight.w500,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20.r);
    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: fontWeight,
              color: foreground,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
