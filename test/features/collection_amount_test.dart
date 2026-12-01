import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart'
    show parseVoucherAmount, parseVoucherResponse;
import 'package:one_pos/core/errors/either.dart';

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

  test('POS-020: Arabic-Indic digits and separators are accepted', () {
    expect(parseVoucherAmount('١٢٫٥'), 12.5);
    expect(parseVoucherAmount('١٬٠٠٠'), 1000);
    expect(parseVoucherAmount('٠'), isNull);
  });

  group('POS-021: voucher save responses', () {
    test('plain text and a voucher number are a saved voucher', () {
      expect(parseVoucherResponse('Saved'), isA<Right>());
      expect(parseVoucherResponse('{"VoucherNumber": 9}'), isA<Right>());
      expect(
        parseVoucherResponse('{"VoucherNumber": 9, "message": "ok"}'),
        isA<Right>(),
      );
    });

    test('a message without any voucher or invoice number is a failure', () {
      final r = parseVoucherResponse('{"message": "Voucher is locked"}');
      expect(r.fold((f) => f.message, (_) => null), 'Voucher is locked');
    });
  });
}
