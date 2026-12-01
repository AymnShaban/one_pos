import 'package:easy_localization/easy_localization.dart';

class ReportFormatters {
  ReportFormatters._();

  static final NumberFormat _threeDecimals = NumberFormat('#,##0.000', 'en_US');
  static final NumberFormat _twoDecimals = NumberFormat('#,##0.00', 'en_US');

  static DateFormat? _dateFormat;
  static String? _dateLocale;

  static DateFormat get _date {
    final locale = Intl.getCurrentLocale();
    if (_dateFormat == null || _dateLocale != locale) {
      _dateFormat = DateFormat('dd/MM/yyyy');
      _dateLocale = locale;
    }
    return _dateFormat!;
  }

  static String date(DateTime date) => _date.format(date);

  static String dateRange(DateTime from, DateTime to) =>
      '${date(from)} - ${date(to)}';

  static String dateString(String value) {
    try {
      return date(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  static String threeDecimals(double? value) =>
      _threeDecimals.format(value ?? 0);

  static String twoDecimalsOrZero(double value) {
    if (value == 0) return '0';
    return _twoDecimals.format(value);
  }
}
