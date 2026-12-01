import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/constants/end_points.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/network/client/generic_data_source.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';

class _Capture implements HttpClientAdapter {
  RequestOptions? request;
  Object? sentBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    sentBody = jsonDecode(utf8.decode(bytes));
    return ResponseBody.fromString(
      '{"invoiceID": 55, "invoiceNo": 1001}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _item = CartItemModel(
  productId: 7,
  productArName: 'أرز',
  productEnName: 'Rice',
  defaultUnitName: 'Piece',
  price: 2.5,
  stockQuantity: 10,
  quantity: 3,
  discountPercent: 10,
  rowNumber: 1,
);

const _request = CreateInvoiceRequest(
  invoicePatternId: 2,
  invoiceDate: '2026/11/25',
  companyBranchId: 4,
  remainder: 0,
  currencyId: 1,
  currencyRate: 1,
  customerId: 60,
  totalValue: 7.5,
  totalDiscount: 0.75,
  finalValue: 6.75,
  payingType: 0,
  prePaid: 6.75,
  createdBy: 'cashier',
  items: [_item],
  payWays: [
    PayReceiptModel(
      payingValue: 6.75,
      payingType: 0,
      receiptNumber: 'R-1',
      payWayName: 'نقدا',
      payWayEnName: 'Cash',
    ),
  ],
);

void main() {
  test('TEST-001: the serialized invoice POST body sent over HTTP', () async {
    final capture = _Capture();
    final ds = NewInvoiceDataSourceImpl(
      GenericDataSource(
        BaseApiConsumer(
          dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
            ..httpClientAdapter = capture,
          retryDelay: Duration.zero,
        ),
      ),
    );

    final result = await ds.createInvoice(_request);

    expect(result.fold((_) => null, (body) => body), isNotNull);
    expect(capture.request!.method, 'POST');
    expect(capture.request!.uri.path, endsWith(EndPoints.createSalesInvoice));

    final body = capture.sentBody! as Map<String, dynamic>;
    expect(body.keys.toSet(), {
      'invoiceID',
      'invoiceDate',
      'companyBranchID',
      'remainder',
      'prePaid',
      'currencyID',
      'rate',
      'customerID',
      'totalValue',
      'totalAddition',
      'totalDiscount',
      'finalValue',
      'payingType',
      'salesInvoiceItems',
      'salesInvoicePayWays',
      'address',
      'createdBy',
      'latitude',
      'longitude',
    });
    expect(body['invoiceID'], 2);
    expect(body['companyBranchID'], 4);
    expect(body['customerID'], 60);
    expect(body['finalValue'], 6.75);
    expect(body['totalDiscount'], 0.75);

    final line = (body['salesInvoiceItems'] as List).single as Map;
    expect(line, {
      'productID': 7,
      'rowNumber': 1,
      'quantity': 3,
      'price': 2.5,
      'notes': '',
      'rowSate': 'N',
      'discountPercent': 10,
    });

    final pay = (body['salesInvoicePayWays'] as List).single as Map;
    expect(pay['payingValue'], 6.75);
    expect(pay['payingType'], 0);
    expect(pay['referenceNo'], 'R-1');
  });

  test(
    'TEST-001: the HTTP body equals CreateInvoiceRequest.toJson()',
    () async {
      final capture = _Capture();
      final ds = NewInvoiceDataSourceImpl(
        GenericDataSource(
          BaseApiConsumer(
            dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
              ..httpClientAdapter = capture,
            retryDelay: Duration.zero,
          ),
        ),
      );
      await ds.createInvoice(_request);
      expect(capture.sentBody, jsonDecode(jsonEncode(_request.toJson())));
    },
  );
}
