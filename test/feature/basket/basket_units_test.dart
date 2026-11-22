// POS-019: basket line identity includes the unit size (REAL HiveServiceImpl
// and REAL basket data sources / BasketBloc).

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/helper/helper.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/feature/main/basket/basket_imports.dart';

ItemModel _unit({required num? unitValue, double price = 1}) =>
    const ItemModel.empty().copyWith(
      productId: 10,
      barCode: 'SAME-BARCODE', // units without their own barcode
      price: price,
      unitValue: unitValue,
    );

void main() {
  late Directory tmp;
  final hive = HiveServiceImpl.instance;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('basket_units');
    await HiveServiceImpl.initAt(tmp.path);
  });
  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });
  setUp(() => hive.clearBasket());

  test('piece and box of one product stay two separate lines', () async {
    await hive.saveBasketItem(_unit(unitValue: 1, price: 1));
    await hive.saveBasketItem(_unit(unitValue: 12, price: 10));
    await hive.saveBasketItem(_unit(unitValue: 12, price: 10));
    final items = await hive.getBasketItems();
    expect(items.length, 2);
    expect(items.firstWhere((i) => i.unitValue == 1).salesQuantity, 1);
    expect(items.firstWhere((i) => i.unitValue == 12).salesQuantity, 2);
  });

  test('a scanned item without unit size matches the base-unit line', () async {
    await hive.saveBasketItem(_unit(unitValue: 1));
    await hive.saveBasketItem(_unit(unitValue: null)); // scan result
    final items = await hive.getBasketItems();
    expect(items.single.salesQuantity, 2);
  });

  test('removing the box unit does not touch the piece line', () async {
    await hive.saveBasketItem(_unit(unitValue: 1));
    await hive.saveBasketItem(_unit(unitValue: 12));
    await DeleteBasketDataSourceImpl(
      hive,
    ).deleteBasketItem(10, 'SAME-BARCODE', unitValue: 12, matchUnit: true);
    final items = await hive.getBasketItems();
    expect(items.single.unitValue, 1);
  });

  test('BasketBloc delete keeps the other unit in state', () async {
    await hive.saveBasketItem(_unit(unitValue: 1));
    await hive.saveBasketItem(_unit(unitValue: 12));
    final bloc = BasketBloc(
      basketDataSource: BasketDataSourceImpl(hive),
      deleteBasketDataSource: DeleteBasketDataSourceImpl(hive),
    );
    bloc.add(const FetchBasketItems());
    await bloc.stream.firstWhere((s) => s.status == Status.success);
    bloc.add(
      const DeleteBasketItem(
        10,
        'SAME-BARCODE',
        unitValue: 12,
        matchUnit: true,
      ),
    );
    final s = await bloc.stream.firstWhere(
      (s) => s.status == Status.success && s.metadata['action'] == 'delete',
    );
    expect(s.items.length, 1);
    expect(s.items.single.unitValue, 1);
    await bloc.close();
  });
}
