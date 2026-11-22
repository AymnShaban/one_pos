import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/money_format.dart';

/// Problem 3: the currency always comes AFTER the amount.
void main() {
  group('formatMoney — currency after the amount', () {
    test('Arabic currency', () {
      expect(formatMoney(9, 'د.ك'), '9.00 د.ك');
    });
    test('English code', () {
      expect(formatMoney(9, 'KWD'), '9.00 KWD');
    });
    test('French (same order, same digits)', () {
      expect(formatMoney(12.5, '€'), '12.50 €');
    });
    test('the amount is always the prefix, currency the suffix', () {
      for (final cur in ['د.ك', 'ج.م', 'KWD', 'SAR', '€']) {
        final s = formatMoney(123.456, cur);
        expect(s.startsWith('123.46'), isTrue, reason: s);
        expect(s.endsWith(cur), isTrue, reason: s);
      }
    });
  });

  group('decimals', () {
    test('default is 2 (the receipt\'s existing format)', () {
      expect(kReceiptMoneyDecimals, 2);
      expect(formatMoney(1.005, 'KWD'), startsWith('1.0'));
      expect(formatMoney(3.5, 'KWD'), '3.50 KWD');
    });
    test('3 decimals (e.g. KWD fils)', () {
      expect(formatMoney(3.5, 'KWD', decimals: 3), '3.500 KWD');
    });
    test('0 decimals', () {
      expect(formatMoney(3.6, 'JPY', decimals: 0), '4 JPY');
    });
  });

  group('edge values', () {
    test('zero', () {
      expect(formatMoney(0, 'KWD'), '0.00 KWD');
    });
    test('negative keeps the sign on the amount, currency after', () {
      expect(formatMoney(-1, 'د.ك'), '-1.00 د.ك');
    });
    test('negative zero never shows a minus', () {
      expect(formatMoney(-0.001, 'KWD'), '0.00 KWD');
      expect(formatAmount(-0.0), '0.00');
    });
    test('large numbers (no grouping, as before)', () {
      expect(formatMoney(1234567.891, 'KWD'), '1234567.89 KWD');
    });
    test('empty / blank currency → bare amount', () {
      expect(formatMoney(9, ''), '9.00');
      expect(formatMoney(9, '  '), '9.00');
    });
  });

  test('ltrIsolate wraps with LRI … PDI for embedding in RTL text', () {
    expect(ltrIsolate('9.00 د.ك'), '\u20669.00 د.ك\u2069');
  });
}
