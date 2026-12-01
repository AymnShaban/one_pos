import 'numeric_input.dart';

class FinancialRules {
  const FinancialRules._();

  static const double discountPercentMax = 100.0;

  static double _sanitize(num? v) {
    if (v == null) return 0;
    final d = v.toDouble();
    if (d.isNaN || d.isInfinite) return 0;
    return d;
  }

  static double nonNegative(num? v) {
    final d = _sanitize(v);
    return d < 0 ? 0 : d;
  }

  static double clampDiscountPercent(num? v) {
    final d = _sanitize(v);
    if (d < 0) return 0;
    if (d > discountPercentMax) return discountPercentMax;
    return d;
  }

  static double lineNet({
    required num quantity,
    required num price,
    num discountPercent = 0,
  }) {
    final q = nonNegative(quantity);
    final p = nonNegative(price);
    final d = clampDiscountPercent(discountPercent);
    final net = q * p * (1 - d / 100);
    return net < 0 ? 0 : net;
  }

  static double percentAmount(num base, num percent) {
    final b = nonNegative(base);
    final pct = clampDiscountPercent(percent);
    return b * pct / 100;
  }

  static double additionAmount(num base, num percent) {
    return nonNegative(base) * nonNegative(percent) / 100;
  }

  static double remaining(num total, num paid) =>
      _sanitize(total) - _sanitize(paid);

  static bool isValidPaymentAmount(num? v) {
    if (v == null) return false;
    final d = v.toDouble();
    return d.isFinite && d >= 0;
  }

  static bool isFullyPaid(num total, num paid, {double epsilon = 0.001}) =>
      _sanitize(paid) + epsilon >= _sanitize(total);

  static double? paymentAmount(String input, {required num remaining}) {
    if (input.trim().isEmpty) {
      final r = _sanitize(remaining);
      return r > 0 ? r : null;
    }
    final v = NumericInput.parse(input);
    if (v == null || v <= 0) return null;
    return v;
  }
}
