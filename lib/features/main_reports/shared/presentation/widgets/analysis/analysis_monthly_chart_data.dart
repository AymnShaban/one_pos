import 'analysis_month_formatter.dart';

class AnalysisMonthlyChartData {
  final List<String> sortedMonths;
  final List<String> allMonths;
  final List<double> values;
  final List<String> monthNumbers;
  final double maxValue;

  const AnalysisMonthlyChartData._({
    required this.sortedMonths,
    required this.allMonths,
    required this.values,
    required this.monthNumbers,
    required this.maxValue,
  });

  factory AnalysisMonthlyChartData.fromTotals(Map<String, double> totals) {
    final sortedMonths = totals.keys.toList()..sort();
    final year = sortedMonths.isNotEmpty
        ? sortedMonths.first.split('-').first
        : DateTime.now().year.toString();
    final allMonths = List<String>.generate(
      12,
      (index) => '$year-${(index + 1).toString().padLeft(2, '0')}',
    );
    final values = allMonths.map((month) => totals[month] ?? 0.0).toList();
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return AnalysisMonthlyChartData._(
      sortedMonths: sortedMonths,
      allMonths: allMonths,
      values: values,
      monthNumbers: allMonths
          .map(AnalysisMonthFormatter.monthNumberFromKey)
          .toList(),
      maxValue: maxValue,
    );
  }
}
