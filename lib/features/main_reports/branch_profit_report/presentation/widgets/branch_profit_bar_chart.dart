import '../../../../../core/theme/app_typography.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../../core/utils/helper.dart';
import 'branch_profit_formatters.dart';

class BranchProfitBarChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final List<String> labels;

  const BranchProfitBarChart({
    super.key,
    required this.values,
    required this.colors,
    required this.labels,
  });

  Color _barColor(int i) {
    final value = values[i];
    if (value == 0) return AppColors.lineColor;
    if (value < 0) return AppColors.red;
    return colors[i];
  }

  @override
  Widget build(BuildContext context) {
    final maxVal = values
        .map((v) => v.abs())
        .fold<double>(0, (a, b) => a > b ? a : b);
    final ceiling = maxVal == 0 ? 1.0 : maxVal * 1.2;
    final hasNegativeValues = values.any((v) => v < 0);
    final interval = hasNegativeValues ? ceiling / 4 : ceiling / 6;
    final barWidth = MediaQuery.sizeOf(context).width < 400 ? 22.0 : 30.0;

    return SizedBox(
      height: 220.h,
      child: BarChart(
        BarChartData(
          maxY: ceiling,
          minY: hasNegativeValues ? -ceiling : 0.0,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawHorizontalLine: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (value) {
              final isZeroLine = hasNegativeValues && value == 0;
              return FlLine(
                color: isZeroLine
                    ? AppColors.ink.withValues(alpha: 0.5)
                    : AppColors.lineColor.withValues(alpha: 0.3),
                strokeWidth: isZeroLine ? 2 : 1,
                dashArray: isZeroLine ? null : [4, 4],
              );
            },
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: AppColors.lineColor, width: 1.5),
              left: BorderSide(color: AppColors.lineColor, width: 1.5),
              right: BorderSide(color: Colors.transparent),
              top: BorderSide(color: Colors.transparent),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipPadding: EdgeInsets.all(12.w),
              tooltipMargin: 8.h,
              getTooltipColor: (group) => Colors.white,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final value = rod.toY;
                final formatted = BranchProfitFormatters.currency(value.abs());
                return BarTooltipItem(
                  '${labels[group.x.toInt()]}\n'
                  '${value < 0 ? '- $formatted' : formatted}',
                  TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.ink,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 55.w,
                interval: interval,
                getTitlesWidget: (value, meta) {
                  if (value == 0 && !hasNegativeValues) {
                    return const SizedBox.shrink();
                  }
                  final display = value < 0
                      ? '-${BranchProfitFormatters.whole(value.abs())}'
                      : BranchProfitFormatters.whole(value);
                  return Padding(
                    padding: EdgeInsetsDirectional.only(start: 4.w),
                    child: Text(
                      display,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: value == 0 ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 55.h,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(values.length, (i) {
            final isNegative = values[i] < 0;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i],
                  color: _barColor(i),
                  width: barWidth,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(isNegative ? 0 : 4.r),
                    bottom: Radius.circular(isNegative ? 4.r : 0),
                  ),
                  borderSide: const BorderSide(color: Colors.transparent),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
