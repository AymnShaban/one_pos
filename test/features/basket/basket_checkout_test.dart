import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/features/basket/basket_imports.dart';
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart'
    show parseVoucherResponse;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';

ItemModel _item({
  int id = 1,
  String barcode = 'B1',
  double price = 10,
  double pad = 0,
  double? customerQty,
  num qty = 1,
  double? lineDiscount,
}) => const ItemModel.empty().copyWith(
  productId: id,
  barCode: barcode,
  productCode: 'P$id',
  price: price,
  priceAfterDiscount: pad,
  customerQuantity: customerQty,
  salesQuantity: qty,
  lineDiscountPercent: lineDiscount,
);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  Future<ResponseBody> Function(RequestOptions) respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) => respond(o);
  @override
  void close({bool force = false}) {}
}

GenericDataSource _generic(
  String body, {
  int status = 200,
  String type = 'application/json',
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
    ..httpClientAdapter = _Adapter(
      (_) async => ResponseBody.fromString(
        body,
        status,
        headers: {
          Headers.contentTypeHeader: [type],
        },
      ),
    );
  return GenericDataSource(
    BaseApiConsumer(dio: dio, retryDelay: Duration.zero),
  );
}

CreateInvoiceRequest _request() => const CreateInvoiceRequest(
  invoicePatternId: 1,
  invoiceDate: '2026-11-21',
  companyBranchId: 3,
  remainder: 0,
  currencyId: 1,
  currencyRate: 1,
  totalValue: 10,
  finalValue: 10,
  payingType: 1,
  items: [],
  payWays: [],
);

class _SlowDataSource implements NewInvoiceDataSource {
  int creates = 0;
  final gate = Completer<Either<Failure, String>>();
  @override
  Future<Either<Failure, String>> createInvoice(CreateInvoiceRequest r) {
    creates++;
    return gate.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('POS-001 offer quantity: rows reconcile with the header total', () {
    test('quantity beyond the offer limit is split into two rows', () {
      final item = _item(price: 10, pad: 8, customerQty: 2, qty: 5);
      expect(item.totalSplitPrice, 46);

      final rows = BasketCheckout.buildItems([item]);
      expect(rows.length, 2);
      expect(rows[0].quantity, 2);
      expect(rows[0].price, 8);
      expect(rows[1].quantity, 3);
      expect(rows[1].price, 10);
      expect(rows.map((r) => r.rowNumber), [1, 2]);
      expect(BasketCheckout.rowsTotal(rows), closeTo(46, 1e-9));
    });

    test('mixed basket: Σ rows == subtotal and row numbers are sequential', () {
      final basket = [
        _item(id: 1, price: 10, pad: 8, customerQty: 2, qty: 5),
        _item(id: 2, barcode: 'B2', price: 3.5, qty: 4),
        _item(
          id: 3,
          barcode: 'B3',
          price: 20,
          pad: 15,
          customerQty: 10,
          qty: 3,
        ),
        _item(id: 4, barcode: 'B4', price: 7.25, qty: 2, lineDiscount: 12.5),
      ];
      final rows = BasketCheckout.buildItems(basket);
      expect(rows.map((r) => r.rowNumber), [1, 2, 3, 4, 5]);
      expect(
        BasketCheckout.rowsTotal(rows),
        closeTo(BasketCheckout.subtotal(basket), 1e-9),
      );
    });

    test(
      'second-unit price (pad > price) keeps the existing flat behaviour',
      () {
        final item = _item(price: 10, pad: 12, qty: 2);
        expect(item.totalSplitPrice, 24);
        final rows = item.toCartItems();
        expect(rows.single.price, 12);
      },
    );
  });

  group('POS-010 manual line discount', () {
    test('100% discount totals zero, in the UI and in the payload', () {
      final item = _item(price: 10, qty: 3, lineDiscount: 100);
      expect(item.totalSplitPrice, 0);
      final rows = BasketCheckout.buildItems([item]);
      expect(rows.single.discountPercent, 100);
      expect(BasketCheckout.rowsTotal(rows), 0);
    });

    test('a discount applies to the whole line (not capped by offer qty)', () {
      final item = _item(price: 10, qty: 4, lineDiscount: 25);
      expect(item.totalSplitPrice, 30);
    });

    test('clearLineDiscount removes it; out-of-range values are clamped', () {
      final item = _item(price: 10, qty: 1, lineDiscount: 150);
      expect(item.totalSplitPrice, 0);
      expect(item.copyWith(clearLineDiscount: true).totalSplitPrice, 10);
    });
  });

  group('POS-015 / POS-007 checkout validation', () {
    test('no branch → blocked (never defaults to branch 1)', () {
      expect(
        BasketCheckout.validate(
          branchId: null,
          finalValue: 10,
          totalPaid: 10,
          hasCustomer: true,
        ),
        CheckoutBlocker.noBranch,
      );
      expect(
        BasketCheckout.validate(
          branchId: 0,
          finalValue: 10,
          totalPaid: 10,
          hasCustomer: true,
        ),
        CheckoutBlocker.noBranch,
      );
    });

    test('unpaid without customer → blocked; with customer → allowed', () {
      expect(
        BasketCheckout.validate(
          branchId: 2,
          finalValue: 10,
          totalPaid: 0,
          hasCustomer: false,
        ),
        CheckoutBlocker.unpaidWithoutCustomer,
      );
      expect(
        BasketCheckout.validate(
          branchId: 2,
          finalValue: 10,
          totalPaid: 4,
          hasCustomer: true,
        ),
        isNull,
      );
    });

    test('fully paid (within rounding tolerance) needs no customer', () {
      expect(
        BasketCheckout.validate(
          branchId: 2,
          finalValue: 33.3333,
          totalPaid: 33.333,
          hasCustomer: false,
        ),
        isNull,
      );
    });

    test('negative total → blocked', () {
      expect(
        BasketCheckout.validate(
          branchId: 2,
          finalValue: -1,
          totalPaid: 0,
          hasCustomer: true,
        ),
        CheckoutBlocker.negativeTotal,
      );
    });
  });

  group('Hive basket (real HiveServiceImpl)', () {
    late Directory tmp;
    final hive = HiveServiceImpl.instance;

    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('basket_test');
      await HiveServiceImpl.initAt(tmp.path);
    });
    tearDownAll(() async {
      await Hive.close();
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    });
    setUp(() => hive.clearBasket());

    test(
      'POS-002 scanning the same barcode again increments the quantity',
      () async {
        final ds = AddToBasketDataSourceImpl(hive);
        final scanned = _item(id: 9, barcode: 'SCAN9');
        final req = AddToBasketRequest(
          customerID: 1,
          productID: scanned.productId,
          productBarcode: scanned.barCode,
          item: scanned,
        );
        await ds.addToBasket(req);
        await ds.addToBasket(req);
        await ds.addToBasket(req);
        final items = await hive.getBasketItems();
        expect(items.single.salesQuantity, 3);
      },
    );

    test(
      'POS-003 removing the last unit by unit barcode deletes the line',
      () async {
        final box = _item(id: 5, barcode: 'BOX-BARCODE');
        await hive.saveBasketItem(box);
        final ds = DeleteBasketDataSourceImpl(hive);
        await ds.deleteBasketItem(5, 'BOX-BARCODE');
        expect(await hive.getBasketItems(), isEmpty);
      },
    );

    test(
      'POS-003 (old bug) a product code never matches a basket line',
      () async {
        await hive.saveBasketItem(_item(id: 5, barcode: 'BOX-BARCODE'));
        await DeleteBasketDataSourceImpl(hive).deleteBasketItem(5, 'P5');
        expect((await hive.getBasketItems()).length, 1);
      },
    );

    test(
      'line discount survives the Hive round-trip (adapter field 39)',
      () async {
        await hive.saveBasketItem(_item(id: 6, barcode: 'B6'));
        final saved = (await hive.getBasketItems()).single;
        await hive.updateBasketItem(saved.copyWith(lineDiscountPercent: 100));
        final reloaded = (await hive.getBasketItems()).single;
        expect(reloaded.lineDiscountPercent, 100);
        expect(reloaded.totalSplitPrice, 0);
      },
    );
  });

  group('POS-008 receipt payment status', () {
    InvoiceDetailsModel invoice(List<InvoiceDetailsPayWay> payWays) =>
        InvoiceDetailsModel(
          invoiceId: 1,
          invoiceNo: 42,
          invoiceDate: DateTime(2026, 11, 20),
          invoiceTypeId: 1,
          totalValue: 50,
          finalValue: 50,
          items: const [],
          payWays: payWays,
        );

    test('an invoice without payments prints paid 0 / remaining = total', () {
      final data = ReceiptRenderMapper.map(
        invoice(const []),
        company: const CompanyReceiptConfig(name: 'ACME'),
        isAr: false,
      );
      expect(data.paid, 0);
      expect(data.remaining, 50);
    });
  });

  group('POS-006 invoice submission success needs an explicit invoice id', () {
    test('parseCreatedInvoice', () {
      expect(
        NewInvoiceDataSourceImpl.parseCreatedInvoice(
          '{"invoiceID":5,"invoiceNo":12}',
        ),
        (5, 12),
      );
      expect(
        NewInvoiceDataSourceImpl.parseCreatedInvoice(
          '{"InvoiceID":"7","InvoiceNo":"3"}',
        ),
        (7, 3),
      );
      expect(NewInvoiceDataSourceImpl.parseCreatedInvoice('OK'), isNull);
      expect(NewInvoiceDataSourceImpl.parseCreatedInvoice(''), isNull);
      expect(
        NewInvoiceDataSourceImpl.parseCreatedInvoice(
          '{"invoiceID":0,"invoiceNo":1}',
        ),
        isNull,
      );
      expect(
        NewInvoiceDataSourceImpl.parseCreatedInvoice('{"message":"done"}'),
        isNull,
      );
    });

    test('a 200 plain-text answer is NOT a success', () async {
      final ds = NewInvoiceDataSourceImpl(_generic('OK', type: 'text/plain'));
      final r = await ds.createInvoice(_request());
      expect(r, isA<Left<Failure, String>>());
      expect(
        (r as Left).value.message,
        NewInvoiceDataSourceImpl.unknownResultKey,
      );
    });

    test('a business rejection keeps the server message', () async {
      final ds = NewInvoiceDataSourceImpl(
        _generic('{"message":"Pattern closed"}'),
      );
      final r = await ds.createInvoice(_request());
      expect((r as Left).value.message, 'Pattern closed');
    });

    test('an explicit invoice id is a success', () async {
      final ds = NewInvoiceDataSourceImpl(
        _generic('{"invoiceID":5,"invoiceNo":12}'),
      );
      final r = await ds.createInvoice(_request());
      expect(r, isA<Right<Failure, String>>());
    });

    test('double tap while submitting sends ONE invoice', () async {
      final ds = _SlowDataSource();
      final bloc = NewInvoiceBloc(dataSource: ds);
      bloc.add(SubmitInvoice(_request()));
      bloc.add(SubmitInvoice(_request()));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      ds.gate.complete(const Right('{"invoiceID":5,"invoiceNo":12}'));
      await bloc.stream.firstWhere((s) => s.submitStatus == Status.success);
      expect(ds.creates, 1);
      await bloc.close();
    });
  });

  group('POS-021 collection responses', () {
    test('a 2xx with an empty or non-JSON body is still a success', () {
      expect(parseVoucherResponse(''), isA<Right>());
      expect(parseVoucherResponse('Saved'), isA<Right>());
      final r = parseVoucherResponse('{"VoucherNumber":77,"InvoiceID":5}');
      expect((r as Right).value.voucherNumber, 77);
    });

    test('updateData<String> returns the raw server body', () async {
      final g = _generic('{"VoucherNumber":9}');
      final r = await g.updateData<String>(endpoint: '/api/x', data: {});
      expect((r as Right).value, contains('"VoucherNumber":9'));
    });
  });

  group('API-002 parsing failures', () {
    test('a row that cannot be parsed is a ParsingFailure, not []', () async {
      final g = _generic('[{"productID":"not-a-number"}]');
      final r = await g.fetchData<ItemModel>(
        endpoint: '/api/products',
        fromJson: ItemModel.fromJson,
      );
      expect(r, isA<Left<Failure, List<ItemModel>>>());
      expect((r as Left).value, isA<ParsingFailure>());
    });

    test('a real empty list is still a success', () async {
      final g = _generic('[]');
      final r = await g.fetchData<ItemModel>(
        endpoint: '/api/products',
        fromJson: ItemModel.fromJson,
      );
      expect((r as Right).value, isEmpty);
    });
  });
}
