import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_colors.dart';

class AnalysisSummaryCard extends StatelessWidget {
  final String title;
  final String totalText;
  final String badgeText;
  final Color accentColor;
  final bool groupTitleWithTotal;
  final Widget chart;

  const AnalysisSummaryCard({
    super.key,
    required this.title,
    required this.totalText,
    required this.badgeText,
    required this.accentColor,
    required this.chart,
    this.groupTitleWithTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
    );
    final total = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        totalText,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.w700,
          fontSize: 24.sp,
        ),
      ),
    );
    final badge = _SummaryBadge(text: badgeText, color: accentColor);

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: accentColor.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: groupTitleWithTotal
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: groupTitleWithTotal
                ? [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: titleText),
                          SizedBox(width: 25.w),
                          Flexible(child: total),
                        ],
                      ),
                    ),
                    badge,
                  ]
                : [
                    Flexible(child: titleText),
                    SizedBox(width: 8.w),
                    Flexible(flex: 2, child: total),
                    SizedBox(width: 8.w),
                    badge,
                  ],
          ),
          SizedBox(height: 14.h),
          chart,
        ],
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _SummaryBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.sp),
      ),
    );
  }
}
