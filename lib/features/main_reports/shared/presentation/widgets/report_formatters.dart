import 'package:one_pos/core/utils/app_date_format.dart';
import 'package:one_pos/core/utils/number_format.dart';

class ReportFormatters {
  ReportFormatters._();

  static String date(DateTime date) => AppDateFormat.localizedDmy(date);

  static String dateRange(DateTime from, DateTime to) =>
      '${date(from)} - ${date(to)}';

  static String dateString(String value) {
    try {
      return date(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  static String threeDecimals(double? value) => formatGrouped(value ?? 0);

  static String twoDecimalsOrZero(double value) {
    if (value == 0) return '0';
    return formatGrouped(value, decimals: 2);
  }
}
