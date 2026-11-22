import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/financial/financial_rules.dart';

void main() {
  group('clampDiscountPercent', () {
    test('clamps into [0, 100] and sanitizes', () {
      expect(FinancialRules.clampDiscountPercent(-10), 0);
      expect(FinancialRules.clampDiscountPercent(0), 0);
      expect(FinancialRules.clampDiscountPercent(50), 50);
      expect(FinancialRules.clampDiscountPercent(100), 100);
      expect(FinancialRules.clampDiscountPercent(150), 100);
      expect(FinancialRules.clampDiscountPercent(double.nan), 0);
      expect(FinancialRules.clampDiscountPercent(double.infinity), 0);
      expect(FinancialRules.clampDiscountPercent(null), 0);
    });
  });

  group('nonNegative', () {
    test('floors at zero', () {
      expect(FinancialRules.nonNegative(-5), 0);
      expect(FinancialRules.nonNegative(3.5), 3.5);
      expect(FinancialRules.nonNegative(double.nan), 0);
    });
  });

  group('lineNet', () {
    test('normal line', () {
      expect(FinancialRules.lineNet(quantity: 2, price: 10), 20);
    });
    test('applies a percentage discount', () {
      expect(FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 50),
          10);
    });
    test('100% discount yields zero, never negative', () {
      expect(
          FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 100),
          0);
      expect(
          FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 150),
          0);
    });
    test('negative price or quantity yields zero', () {
      expect(FinancialRules.lineNet(quantity: -2, price: 10), 0);
      expect(FinancialRules.lineNet(quantity: 2, price: -10), 0);
    });
    test('rounding is predictable (double arithmetic)', () {
      expect(FinancialRules.lineNet(quantity: 3, price: 0.1),
          closeTo(0.3, 1e-9));
    });
  });

  group('percentAmount / additionAmount', () {
    test('percentAmount never exceeds the base (discount clamp)', () {
      expect(FinancialRules.percentAmount(100, 25), 25);
      expect(FinancialRules.percentAmount(100, 150), 100); // clamped to base
      expect(FinancialRules.percentAmount(-100, 25), 0);
    });
    test('additionAmount is floored at 0 but not capped', () {
      expect(FinancialRules.additionAmount(100, 50), 50);
      expect(FinancialRules.additionAmount(100, 200), 200); // no cap
      expect(FinancialRules.additionAmount(100, -10), 0);
    });
  });

  group('remaining', () {
    test('subtracts paid from total; overpayment is negative (credit)', () {
      expect(FinancialRules.remaining(100, 30), 70);
      expect(FinancialRules.remaining(100, 120), -20);
    });
  });

  group('isValidPaymentAmount', () {
    test('accepts finite non-negatives only', () {
      expect(FinancialRules.isValidPaymentAmount(10), isTrue);
      expect(FinancialRules.isValidPaymentAmount(0), isTrue);
      expect(FinancialRules.isValidPaymentAmount(-1), isFalse);
      expect(FinancialRules.isValidPaymentAmount(null), isFalse);
      expect(FinancialRules.isValidPaymentAmount(double.infinity), isFalse);
      expect(FinancialRules.isValidPaymentAmount(double.nan), isFalse);
    });
  });

  group('isFullyPaid', () {
    test('tolerant of float rounding, strict on underpayment', () {
      expect(FinancialRules.isFullyPaid(100, 100), isTrue);
      expect(FinancialRules.isFullyPaid(100, 99.9999), isTrue); // within epsilon
      expect(FinancialRules.isFullyPaid(100, 99), isFalse);
      expect(FinancialRules.isFullyPaid(100, 120), isTrue); // overpaid
    });
  });
}
