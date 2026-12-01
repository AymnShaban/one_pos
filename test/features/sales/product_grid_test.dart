import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/widgets/product/product_tile_metrics.dart';
import 'package:one_pos/core/widgets/product/product_item_selector.dart';

import '../../helpers/pump_app.dart';
import 'pos_fixtures.dart';

ItemModel _plain(int id, String en) => const ItemModel.empty().copyWith(
  productId: id,
  barCode: 'P$id',
  productArName: 'منتج $id',
  productEnName: en,
  price: 5,
  priceAfterDiscount: 5,
  stockQuantity: 10,
  unitArName: 'قطعة',
  unitEnName: 'Piece',
);

Widget _grid(List<ItemModel> items) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => testBasketBloc()),
    BlocProvider(create: (_) => testAddToBasketBloc()),
    BlocProvider(create: (_) => testInvoiceSetupBloc()),
  ],
  child: Scaffold(
    body: CustomScrollView(
      slivers: [
        ProductGridSliver(
          items: items,
          itemBuilder: (_, i) => ProductItemSelector(product: items[i]),
        ),
      ],
    ),
  ),
);

void main() {
  tearDown(() async => GetIt.I.reset());

  group('ProductTileNeeds', () {
    final all = posSampleProducts();
    test('plain products need no extra rows', () {
      final n = ProductTileNeeds.of([_plain(1, 'a'), _plain(2, 'b')]);
      expect(n.unitPicker, isFalse);
      expect(n.extraPriceLines, 0);
    });
    test('an offer fits on the price line (no extra row)', () {
      final n = ProductTileNeeds.of([all[2]]);
      expect(n.extraPriceLines, 0);
    });
    test('an offer with a purchase limit reserves the after-limit line', () {
      expect(ProductTileNeeds.of([all[3]]).extraPriceLines, 1);
    });
    test('several units reserve the unit picker', () {
      final n = ProductTileNeeds.of([all[4]]);
      expect(n.unitPicker, isTrue);
      expect(n.extraPriceLines, 0);
    });
  });

  testWidgets('columns: two on phones, more on tablets, never wider tiles', (
    tester,
  ) async {
    await pumpApp(tester, const SizedBox());
    expect(ProductGridSliver.columnsFor(288), 2);
    expect(ProductGridSliver.columnsFor(380), 2);
    for (final w in [700.0, 830.0, 1100.0, 1550.0]) {
      expect(
        ProductGridSliver.tileWidthFor(w),
        lessThanOrEqualTo(ProductTileMetrics.maxTileWidth),
      );
      expect(ProductGridSliver.columnsFor(w), greaterThan(2));
    }
  });

  final plain = [
    for (var i = 0; i < 12; i++)
      _plain(i, i.isEven ? 'Rice' : 'A very long product name that wraps'),
  ];
  for (final viewport in testViewports.entries) {
    for (final scale in const [1.0, 1.25]) {
      for (final locale in const [Locale('en'), Locale('ar'), Locale('fr')]) {
        testWidgets('plain catalogue · ${viewport.key} · x$scale · '
            '${locale.languageCode}', (tester) async {
          await pumpApp(
            tester,
            _grid(plain),
            size: viewport.value,
            textScale: scale,
            locale: locale,
          );
          await tester.pumpAndSettle();
          expect(takeLayoutErrors(tester), isEmpty);
        });
      }
    }
  }

  testWidgets('a plain catalogue keeps the compact phone tile', (tester) async {
    await pumpApp(tester, _grid(plain), size: const Size(360, 800));
    await tester.pumpAndSettle();
    final compact = tester.getSize(find.byType(ProductItemSelector).first);
    expect(compact.width, closeTo(159, 1));
    expect(compact.height, lessThanOrEqualTo(221 * 1.05));
  });
}
