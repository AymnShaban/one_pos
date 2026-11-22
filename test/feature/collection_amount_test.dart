// POS-020: voucher amount parsing (REAL parseVoucherAmount).
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/invoice_collection/invoice_collection_imports.dart'
    show parseVoucherAmount;

void main() {
  test('accepts positive amounts', () {
    expect(parseVoucherAmount('10'), 10);
    expect(parseVoucherAmount(' 12.500 '), 12.5);
    expect(parseVoucherAmount('1,000'), 1000);
  });

  test('rejects zero, negative and non-numeric input', () {
    for (final bad in [
      '',
      'abc',
      '0',
      '0.000',
      '-5',
      '1e3',
      '.',
      '5.',
      '1.2.3',
    ]) {
      expect(parseVoucherAmount(bad), isNull, reason: bad);
    }
  });
}
