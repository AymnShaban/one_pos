import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';

void main() {
  String? r(String body) => NewInvoiceDataSourceImpl.rejectionMessage(body);

  test('{message} without an invoice id is a refusal', () {
    expect(
      r('{"message":"Invoice is posted and cannot be edited"}'),
      'Invoice is posted and cannot be edited',
    );
  });

  test('a body carrying the invoice id is a success', () {
    expect(r('{"invoiceID":12,"message":"updated"}'), isNull);
    expect(r('{"InvoiceID":12}'), isNull);
  });

  test('plain / empty / non-JSON bodies are not treated as refusals', () {
    expect(r(''), isNull);
    expect(r('OK'), isNull);
    expect(r('[1,2]'), isNull);
    expect(r('{"message":"  "}'), isNull);
  });
}
