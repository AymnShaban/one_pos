// API-001 (barcode path encoding) and API-016 (last invoice number parsing)
// through the REAL data sources, GenericDataSource and BaseApiConsumer.
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/helper/helper.dart';
import 'package:one_pos/core/http/api_consumer.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body);
  final String body;
  final paths = <String>[];
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    paths.add(o.uri.toString());
    return ResponseBody.fromString(body, 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

GenericDataSource _generic(_Adapter a) => GenericDataSource(BaseApiConsumer(
      dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
        ..httpClientAdapter = a,
      retryDelay: Duration.zero,
    ));

void main() {
  test('API-001 a scanned barcode is sent as ONE encoded path segment',
      () async {
    final a = _Adapter('{"productID": 1}');
    await ProductSearchDataSourceImpl(_generic(a)).searchByBarcode('A/B?C#1');
    expect(a.paths.single, contains('A%2FB%3FC%231'));
    expect(a.paths.single, isNot(contains('?C')));
  });

  test('API-016 last invoice number: numeric → +1, anything else → failure',
      () async {
    final ok = await NewInvoiceDataSourceImpl(_generic(_Adapter('"41"')))
        .getLastInvoiceId(1);
    expect((ok as Right).value, 42);

    final bad = await NewInvoiceDataSourceImpl(
      _generic(_Adapter('{"message":"no pattern"}')),
    ).getLastInvoiceId(1);
    expect(bad, isA<Left>());
  });
}
