import 'numeric_input.dart';

final RegExp _trailingZeros = RegExp(r'0+$');

abstract final class Quantity {
  static const int decimals = 3;
  static const int _factor = 1000;

  static num round(num value) {
    if (value is int) return value;
    if (!value.isFinite) return value;
    final r = (value * _factor).round() / _factor;
    return r == r.truncateToDouble() ? r.toInt() : r;
  }

  static num sum(Iterable<num> values) =>
      round(values.fold<num>(0, (s, v) => s + round(v)));

  static num difference(num a, num b) => round(round(a) - round(b));

  static bool isWhole(num value) => round(value) is int;

  static int wholeFloor(num value) => round(value).floor();

  static bool exceedsStock(num requested, num stock) =>
      round(stock) > 0 && round(requested) > round(stock);

  static num? parse(String raw) {
    final v = NumericInput.parse(raw);
    return v == null ? null : round(v);
  }

  static String format(num value) {
    final r = round(value);
    if (r is int) return r.toString();
    var t = r.toStringAsFixed(decimals);
    t = t.replaceFirst(_trailingZeros, '');
    return t.endsWith('.') ? t.substring(0, t.length - 1) : t;
  }
}
