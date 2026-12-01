import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/financial_rules.dart';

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
      expect(
        FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 50),
        10,
      );
    });
    test('100% discount yields zero, never negative', () {
      expect(
        FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 100),
        0,
      );
      expect(
        FinancialRules.lineNet(quantity: 2, price: 10, discountPercent: 150),
        0,
      );
    });
    test('negative price or quantity yields zero', () {
      expect(FinancialRules.lineNet(quantity: -2, price: 10), 0);
      expect(FinancialRules.lineNet(quantity: 2, price: -10), 0);
    });
    test('rounding is predictable (double arithmetic)', () {
      expect(
        FinancialRules.lineNet(quantity: 3, price: 0.1),
        closeTo(0.3, 1e-9),
      );
    });
  });

  group('percentAmount / additionAmount', () {
    test('percentAmount never exceeds the base (discount clamp)', () {
      expect(FinancialRules.percentAmount(100, 25), 25);
      expect(FinancialRules.percentAmount(100, 150), 100);
      expect(FinancialRules.percentAmount(-100, 25), 0);
    });
    test('additionAmount is floored at 0 but not capped', () {
      expect(FinancialRules.additionAmount(100, 50), 50);
      expect(FinancialRules.additionAmount(100, 200), 200);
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
      expect(FinancialRules.isFullyPaid(100, 99.9999), isTrue);
      expect(FinancialRules.isFullyPaid(100, 99), isFalse);
      expect(FinancialRules.isFullyPaid(100, 120), isTrue);
    });
  });

  group('paymentAmount', () {
    test('an empty field pays the full remaining amount', () {
      expect(FinancialRules.paymentAmount('', remaining: 40), 40);
      expect(FinancialRules.paymentAmount('   ', remaining: 40), 40);
    });

    test('an empty field with nothing remaining adds no payment', () {
      expect(FinancialRules.paymentAmount('', remaining: 0), isNull);
    });

    test('zero and negative amounts are rejected, never replaced', () {
      expect(FinancialRules.paymentAmount('0', remaining: 40), isNull);
      expect(FinancialRules.paymentAmount('-5', remaining: 40), isNull);
    });

    test('text that is not a number is rejected', () {
      expect(FinancialRules.paymentAmount('abc', remaining: 40), isNull);
      expect(FinancialRules.paymentAmount('1.2.3', remaining: 40), isNull);
    });

    test('Arabic-Indic digits and decimal commas are accepted', () {
      expect(FinancialRules.paymentAmount('١٠', remaining: 40), 10);
      expect(FinancialRules.paymentAmount('۵', remaining: 40), 5);
      expect(FinancialRules.paymentAmount('5,5', remaining: 40), 5.5);
      expect(FinancialRules.paymentAmount('٢٫٥', remaining: 40), 2.5);
    });

    test('a partial amount is kept as typed', () {
      expect(FinancialRules.paymentAmount('12.75', remaining: 40), 12.75);
    });
  });
}
