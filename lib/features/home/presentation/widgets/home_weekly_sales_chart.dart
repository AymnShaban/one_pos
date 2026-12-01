part of '../../home_imports.dart';

class HomeWeeklySalesChart extends StatelessWidget {
  final List<HomeWeeklySalesDay> days;
  final int selectedIndex;
  final ValueChanged<HomeWeeklySalesDay> onSelect;

  const HomeWeeklySalesChart({
    super.key,
    required this.days,
    required this.selectedIndex,
    required this.onSelect,
  });

  static double get height => 236.h;
  static double get slotPadding => 6.h;
  static double get valueLabelHeight => 14.h;
  static double get valueGap => 4.h;
  static double get labelGap => 8.h;
  static double get labelHeight => 30.h;
  static double get barAreaHeight =>
      height -
      2 * slotPadding -
      valueLabelHeight -
      valueGap -
      labelGap -
      labelHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: HomeWeeklySalesBar(
                day: days[i],
                selected: i == selectedIndex,
                onTap: () => onSelect(days[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class HomeWeeklySalesLegend extends StatelessWidget {
  const HomeWeeklySalesLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16.w,
      runSpacing: 8.h,
      children: [
        HomeWeeklySalesLegendItem(
          label: 'home.weekly_sales_legend_daily'.tr(),
          color: HomeWeeklySalesPalette.bar,
        ),
        HomeWeeklySalesLegendItem(
          label: 'home.weekly_sales_legend_peak'.tr(),
          gradient: HomeWeeklySalesPalette.peak,
        ),
        HomeWeeklySalesLegendItem(
          label: 'home.weekly_sales_legend_today'.tr(),
          color: HomeWeeklySalesPalette.today,
        ),
      ],
    );
  }
}

class HomeWeeklySalesLegendItem extends StatelessWidget {
  final String label;
  final Color? color;
  final Gradient? gradient;

  const HomeWeeklySalesLegendItem({
    super.key,
    required this.label,
    this.color,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: color,
            gradient: gradient,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: HomeWeeklySalesPalette.label,
          ),
        ),
      ],
    );
  }
}
