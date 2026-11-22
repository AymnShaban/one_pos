import 'package:easy_localization/easy_localization.dart';

/// UI-005: month names follow the app language (keys `month_names.1..12`)
/// instead of always being Arabic.
class AnalysisMonthFormatter {
  const AnalysisMonthFormatter._();

  static String _name(int month) {
    final key = 'month_names.$month';
    final value = key.tr();
    // Fallback to the Arabic list if translations aren't loaded.
    return value == key ? monthNames[month - 1] : value;
  }

  static const List<String> monthNames = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String monthName(int month) => _name(month);

  static String monthNameFromKey(String monthKey) {
    final date = DateTime.parse('$monthKey-01');
    return _name(date.month);
  }

  static String monthYearFromKey(String monthKey) {
    try {
      final parts = monthKey.split('-');
      if (parts.length == 2) {
        final month = int.parse(parts[1]);
        return '${_name(month)} ${parts[0]}';
      }
    } catch (e) {
      return monthKey;
    }
    return monthKey;
  }

  static String monthNumberFromKey(String monthKey) {
    try {
      final parts = monthKey.split('-');
      if (parts.length == 2) {
        return int.parse(parts[1]).toString();
      }
    } catch (e) {
      return monthKey;
    }
    return monthKey;
  }

  static String monthRange(List<String> sortedMonths) {
    if (sortedMonths.isEmpty) return '';
    final firstParts = sortedMonths.first.split('-');
    final lastParts = sortedMonths.last.split('-');
    if (firstParts.length == 2 && lastParts.length == 2) {
      final firstMonth = int.parse(firstParts[1]);
      final lastMonth = int.parse(lastParts[1]);
      return '${monthName(firstMonth)} - ${monthName(lastMonth)} ';
    }
    return '';
  }
}
