part of '../../home_imports.dart';

class HomeWeeklySalesBar extends StatelessWidget {
  final HomeWeeklySalesDay day;
  final bool selected;
  final VoidCallback onTap;

  static const double barWidthFactor = 0.68;
  static double get maxBarWidth => 44.w;

  const HomeWeeklySalesBar({
    super.key,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  BoxDecoration _decoration() {
    final radius = BorderRadius.circular(8.r);
    if (day.isPeak) {
      return BoxDecoration(
        gradient: HomeWeeklySalesPalette.peak,
        borderRadius: radius,
      );
    }
    final Color color;
    if (day.isToday) {
      color = HomeWeeklySalesPalette.today;
    } else if (day.hasValue) {
      color = HomeWeeklySalesPalette.bar;
    } else {
      color = HomeWeeklySalesPalette.empty;
    }
    return BoxDecoration(color: color, borderRadius: radius);
  }

  InlineSpan _tooltip(BuildContext context) {
    final total = day.total;
    final count = day.invoiceCount;
    final muted = TextStyle(
      color: AppColors.whiteColor.withValues(alpha: 0.72),
      fontSize: 11.sp,
      height: 1.5,
    );
    final strong = TextStyle(
      color: AppColors.whiteColor,
      fontSize: 12.sp,
      fontWeight: FontWeight.w700,
      height: 1.5,
    );
    return TextSpan(
      children: [
        TextSpan(
          text: HomeWeeklySalesFormat.weekdayFull(context, day.date),
          style: strong.copyWith(fontSize: 13.sp),
        ),
        TextSpan(
          text: '\n${HomeWeeklySalesFormat.fullDate(context, day.date)}',
          style: muted,
        ),
        TextSpan(text: '\n${'home.weekly_sales_total'.tr()}: ', style: muted),
        TextSpan(
          text: total == null
              ? 'home.weekly_sales_no_data'.tr()
              : ltrIsolate(formatAmount(total)),
          style: strong,
        ),
        TextSpan(
          text: '\n${'home.weekly_sales_invoices'.tr()}: ',
          style: muted,
        ),
        TextSpan(
          text: count == null
              ? 'home.weekly_sales_not_available'.tr()
              : '$count',
          style: strong,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final barHeight = math.max(
      4.h,
      day.ratio * HomeWeeklySalesChart.barAreaHeight,
    );
    final accent = selected
        ? HomeWeeklySalesPalette.today
        : HomeWeeklySalesPalette.label;
    final total = day.total;
    final valueText = total == null
        ? ''
        : HomeWeeklySalesFormat.compactAmount(context, total);

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${HomeWeeklySalesFormat.weekdayFull(context, day.date)} '
          '${HomeWeeklySalesFormat.fullDate(context, day.date)}',
      value: total == null ? 'home.weekly_sales_no_data'.tr() : valueText,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        richMessage: _tooltip(context),
        triggerMode: TooltipTriggerMode.tap,
        onTriggered: onTap,
        showDuration: const Duration(seconds: 4),
        preferBelow: false,
        verticalOffset: HomeWeeklySalesChart.height / 2,
        excludeFromSemantics: true,
        textAlign: TextAlign.start,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.textDark,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 1.5.w),
          padding: EdgeInsets.symmetric(
            vertical: HomeWeeklySalesChart.slotPadding,
          ),
          decoration: BoxDecoration(
            color: selected
                ? HomeWeeklySalesPalette.selectedSlot
                : AppColors.transparent,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: HomeWeeklySalesChart.valueLabelHeight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          valueText,
                          maxLines: 1,
                          textDirection: ui.TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: HomeWeeklySalesChart.valueGap),
                    FractionallySizedBox(
                      widthFactor: barWidthFactor,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxBarWidth),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            width: double.infinity,
                            height: barHeight,
                            decoration: _decoration(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: HomeWeeklySalesChart.labelGap),
              SizedBox(
                height: HomeWeeklySalesChart.labelHeight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        HomeWeeklySalesFormat.weekdayShort(day.date),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: accent,
                        ),
                      ),
                      Text(
                        '${day.date.day}/${day.date.month}',
                        maxLines: 1,
                        textDirection: ui.TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: HomeWeeklySalesPalette.label,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
