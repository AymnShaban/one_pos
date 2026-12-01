import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/widgets/product/product_counter_box.dart';
import 'package:one_pos/core/widgets/product/product_line_quantities.dart';
import 'package:one_pos/core/widgets/product/product_unit_selector.dart';
import 'package:one_pos/core/widgets/product/product_item.dart';

import '../../helpers/pump_app.dart';
import 'pos_fixtures.dart';

ItemModel _line(ItemModel product, ProductUnit unit, num quantity) =>
    product.copyWith(unitValue: unit.unitValue, salesQuantity: quantity);

void main() {
  tearDown(() async => GetIt.I.reset());

  final product = posSampleProducts()[4];
  final piece = product.units[0];
  final carton = product.units[1];

  group('ProductLineQuantities', () {
    test('keeps one quantity per unit line of the product', () {
      final lines = ProductLineQuantities.of(product.productId, [
        _line(product, piece, 3),
        _line(product, carton, 2),
        posSampleProducts()[0].copyWith(salesQuantity: 9),
      ]);

      expect(lines.byLine.length, 2);
      expect(lines.quantityOf(product.copyWith(unitValue: 1)), 3);
      expect(lines.quantityOf(product.copyWith(unitValue: 24)), 2);
    });

    test('a unit without a line has quantity zero', () {
      final lines = ProductLineQuantities.of(product.productId, [
        _line(product, piece, 1),
      ]);
      expect(lines.quantityOf(product.copyWith(unitValue: 24)), 0);
    });

    test('whole-number unit sizes match regardless of num type', () {
      final lines = ProductLineQuantities.of(product.productId, [
        product.copyWith(unitValue: 24.0, salesQuantity: 4),
      ]);
      expect(lines.quantityOf(product.copyWith(unitValue: 24)), 4);
    });

    test('value equality lets the selector skip identical rebuilds', () {
      final a = ProductLineQuantities.of(product.productId, [
        _line(product, piece, 1),
      ]);
      final b = ProductLineQuantities.of(product.productId, [
        _line(product, piece, 1),
      ]);
      expect(a, b);
    });
  });

  testWidgets(
    'switching the unit shows the quantity of the selected unit line only',
    (tester) async {
      final lines = ProductLineQuantities.of(product.productId, [
        _line(product, piece, 3),
      ]);
      await pumpApp(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => testBasketBloc()),
            BlocProvider(create: (_) => testAddToBasketBloc()),
            BlocProvider(create: (_) => testInvoiceSetupBloc()),
          ],
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 300,
                child: EnhancedProductItem(
                  product: product,
                  initialQuantity: 0,
                  lineQuantities: lines,
                ),
              ),
            ),
          ),
        ),
      );

      int counter() => tester
          .widget<ProductCounterBox>(find.byType(ProductCounterBox))
          .quantity;

      expect(counter(), 3);

      tester
          .widget<ProductUnitSelector>(find.byType(ProductUnitSelector))
          .onChanged(carton);
      await tester.pump();
      expect(counter(), 0);

      tester
          .widget<ProductUnitSelector>(find.byType(ProductUnitSelector))
          .onChanged(piece);
      await tester.pump();
      expect(counter(), 3);
    },
  );
}
