import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/quantity.dart';
import 'package:one_pos/features/stock_taking/data/models/add_stock_items_request.dart';
import 'package:one_pos/features/stock_taking/data/models/invoice_product.dart';
import 'package:one_pos/features/stock_taking/presentation/manager/invoice_bloc/invoice_state.dart';

InvoiceProduct _p(num stock, num real) => InvoiceProduct(
  id: 'id-$stock-$real',
  productId: 1,
  barcode: 'B',
  quantity: 1,
  productArName: 'a',
  productEnName: 'a',
  stockQuantity: stock,
  realQuantity: real,
);

void main() {
  group('Quantity', () {
    test('integers are unchanged', () {
      expect(Quantity.round(3), 3);
      expect(Quantity.format(3), '3');
      expect(Quantity.sum([1, 2, 3]), 6);
      expect(Quantity.difference(5, 7), -2);
      expect(Quantity.isWhole(4), isTrue);
    });

    test('floating noise is removed', () {
      expect(Quantity.sum([0.1, 0.2]), 0.3);
      expect(Quantity.format(0.1 + 0.2), '0.3');
      expect(Quantity.difference(2.7, 2.5), 0.2);
      expect(Quantity.round(2.9999999999), 3);
      expect(Quantity.isWhole(2.9999999999), isTrue);
      expect(Quantity.isWhole(2.5), isFalse);
      expect(Quantity.format(2.725), '2.725');
      expect(Quantity.format(2.5), '2.5');
    });

    test('parse accepts Arabic-Indic digits and , / ٫ separators', () {
      expect(Quantity.parse('2.5'), 2.5);
      expect(Quantity.parse('2,5'), 2.5);
      expect(Quantity.parse('٢٫٥'), 2.5);
      expect(Quantity.parse('۳'), 3);
      expect(Quantity.parse(' 7 '), 7);
      expect(Quantity.parse('.5'), 0.5);
    });

    test('parse rejects garbage instead of defaulting', () {
      for (final bad in ['', 'abc', '1.2.3', '1e400', '--1', '2,5,1']) {
        expect(Quantity.parse(bad), isNull, reason: bad);
      }
    });

    test('stock cap compares fractional stock exactly', () {
      expect(Quantity.exceedsStock(1, 0.5), isTrue);
      expect(Quantity.exceedsStock(2, 2.7), isFalse);
      expect(Quantity.exceedsStock(3, 2.7), isTrue);
      expect(Quantity.wholeFloor(2.7), 2);
      expect(Quantity.exceedsStock(5, 5), isFalse);
      expect(Quantity.exceedsStock(6, 5), isTrue);
      expect(Quantity.exceedsStock(100, 0), isFalse);
    });
  });

  group('stock-taking lines', () {
    test('diff has no floating noise', () {
      expect(_p(2.5, 2.7).diff, 0.2);
      expect(_p(10, 7).diff, -3);
    });

    test('state total quantity is exact', () {
      final s = InvoiceLoaded(products: [_p(0, 0.1), _p(0, 0.2)]);
      expect(s.totalQuantity, 0.3);
    });
  });

  group('AddStockItemsRequest.fromCounts', () {
    test(
      'whole counts are sent as integers (noise rounded, not truncated)',
      () {
        final r = AddStockItemsRequest.fromCounts(
          storeCode: '4',
          counts: [
            (mtid: '1', qty: 3, barcode: 'a'),
            (mtid: '2', qty: 2.9999999999, barcode: 'b'),
          ],
        )!;
        expect(r.toJson()['items'], [
          {'mtid': '1', 'qty': 3, 'barcode': 'a'},
          {'mtid': '2', 'qty': 3, 'barcode': 'b'},
        ]);
      },
    );

    test('a fractional count is never truncated: nothing is sent', () {
      final r = AddStockItemsRequest.fromCounts(
        storeCode: '4',
        counts: [
          (mtid: '1', qty: 3, barcode: 'a'),
          (mtid: '2', qty: 0.5, barcode: 'b'),
        ],
      );
      expect(r, isNull);
    });
  });
}
