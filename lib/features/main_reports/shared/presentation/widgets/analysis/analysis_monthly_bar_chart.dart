import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'analysis_monthly_chart_data.dart';

class AnalysisMonthlyBarChart extends StatelessWidget {
  final AnalysisMonthlyChartData data;
  final Color color;
  final double chartHeight;
  final double barMaxHeight;
  final double minBarHeight;
  final double emptyBarHeight;
  final double barSpacing;
  final double labelGap;
  final double labelFontSize;

  const AnalysisMonthlyBarChart({
    super.key,
    required this.data,
    required this.color,
    required this.chartHeight,
    required this.barMaxHeight,
    required this.minBarHeight,
    required this.emptyBarHeight,
    required this.barSpacing,
    required this.labelGap,
    required this.labelFontSize,
  });

  double _barHeight(double value) {
    if (data.maxValue <= 0) return emptyBarHeight;
    return (value / data.maxValue * barMaxHeight).clamp(
      minBarHeight,
      barMaxHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final values = data.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: chartHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: values
                .map(
                  (value) => Expanded(
                    child: Container(
                      height: _barHeight(value),
                      margin: EdgeInsets.symmetric(horizontal: barSpacing),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: value > 0 ? 0.85 : 0.15),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3.r),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        SizedBox(height: labelGap),
        Row(
          children: List.generate(
            values.length,
            (i) => Expanded(
              child: Text(
                data.monthNumbers[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: labelFontSize,
                  color: color.withValues(alpha: values[i] > 0 ? 0.8 : 0.25),
                  fontWeight: values[i] > 0
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
