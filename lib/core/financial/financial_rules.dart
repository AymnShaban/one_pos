/// Phase-03 (D-03) — pure, centralized financial guards.
///
/// These are the *mathematical* bounds that keep client-side amounts
/// consistent and prevent impossible values (negative line/invoice totals,
/// negative payments, discounts larger than the base). They are NOT business
/// policy: a *role-based* maximum discount, an overpayment/credit rule, or a
/// tax rule would require the ERP contract and is NOT invented here
/// (see QA_PHASE_03_FINANCIAL.md).
///
/// Every input is sanitized (NaN / Infinity / null → 0) so a bad parse can
/// never propagate into a total.
class FinancialRules {
  const FinancialRules._();

  /// The upper bound on a *percentage discount*. 100% is the point at which a
  /// line/invoice total reaches zero; beyond it the total would go negative.
  /// This is arithmetic, not a per-role policy cap.
  static const double discountPercentMax = 100.0;

  static double _sanitize(num? v) {
    if (v == null) return 0;
    final d = v.toDouble();
    if (d.isNaN || d.isInfinite) return 0;
    return d;
  }

  /// Clamp to `>= 0` (prices, quantities, additions).
  static double nonNegative(num? v) {
    final d = _sanitize(v);
    return d < 0 ? 0 : d;
  }

  /// Clamp a discount percentage into `[0, 100]`.
  static double clampDiscountPercent(num? v) {
    final d = _sanitize(v);
    if (d < 0) return 0;
    if (d > discountPercentMax) return discountPercentMax;
    return d;
  }

  /// Net total of a single line: `qty * price * (1 - discount% / 100)`, with
  /// all inputs bounded so the result can never be negative. Mirrors the
  /// existing `CartItemModel.lineTotal` formula, only made safe.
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

  /// Amount of a percentage discount applied to [base]; never exceeds [base]
  /// (because the percent is clamped to <= 100) and never negative.
  static double percentAmount(num base, num percent) {
    final b = nonNegative(base);
    final pct = clampDiscountPercent(percent);
    return b * pct / 100;
  }

  /// Amount of a percentage *addition* (surcharge) applied to [base]. Additions
  /// only increase the total, so they are bounded to `>= 0` but have no upper
  /// cap (no evidence of one).
  static double additionAmount(num base, num percent) {
    return nonNegative(base) * nonNegative(percent) / 100;
  }

  /// Remaining balance = total - paid. May be negative when the customer
  /// overpaid (a credit / change) — that interpretation is the backend's, so
  /// this does not force it to zero.
  static double remaining(num total, num paid) =>
      _sanitize(total) - _sanitize(paid);

  /// A payment amount is valid when it is a finite, non-negative number.
  /// (Zero and overpayment policy are deliberately left to existing behavior /
  /// the backend — see the QA doc.)
  static bool isValidPaymentAmount(num? v) {
    if (v == null) return false;
    final d = v.toDouble();
    return d.isFinite && d >= 0;
  }

  /// Whether [paid] covers [total] within a small rounding tolerance. Prevents
  /// a floating-point underpayment from being read as fully paid, and vice
  /// versa.
  static bool isFullyPaid(num total, num paid, {double epsilon = 0.001}) =>
      _sanitize(paid) + epsilon >= _sanitize(total);
}
