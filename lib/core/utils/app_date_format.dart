import 'package:intl/intl.dart';

abstract final class AppDateFormat {
  static DateFormat? _displayFormat;
  static String? _displayLocale;

  static String twoDigits(int value) => value.toString().padLeft(2, '0');

  static String _year(int value) => value.toString().padLeft(4, '0');

  static String ymdDash(DateTime date) =>
      '${_year(date.year)}-${twoDigits(date.month)}-${twoDigits(date.day)}';

  static String ymdSlash(DateTime date) =>
      '${_year(date.year)}/${twoDigits(date.month)}/${twoDigits(date.day)}';

  static String dmySlash(DateTime date) =>
      '${twoDigits(date.day)}/${twoDigits(date.month)}/${_year(date.year)}';

  static String dmyDash(DateTime date) =>
      '${twoDigits(date.day)}-${twoDigits(date.month)}-${_year(date.year)}';

  static String hourMinute(DateTime date) =>
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';

  static String ymdSlashWithTime(DateTime date) =>
      '${ymdSlash(date)}  ${hourMinute(date)}';

  static String ymdSlashFromString(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : ymdSlash(date);
  }

  static String localizedDmy(DateTime date) {
    final locale = Intl.getCurrentLocale();
    if (_displayFormat == null || _displayLocale != locale) {
      _displayFormat = DateFormat('dd/MM/yyyy');
      _displayLocale = locale;
    }
    return _displayFormat!.format(date);
  }
}
