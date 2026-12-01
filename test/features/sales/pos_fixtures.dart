import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/features/basket/basket_imports.dart';
import 'package:one_pos/features/invoice_setup/invoice_setup_imports.dart';

class FakeBasketDataSource extends Fake implements BasketDataSource {}

class FakeDeleteBasketDataSource extends Fake
    implements DeleteBasketDataSource {}

class FakeAddToBasketDataSource extends Fake implements AddToBasketDataSource {}

class FakeInvoiceSetupDataSource extends Fake
    implements InvoiceSetupDataSource {}

BasketBloc testBasketBloc() => BasketBloc(
  basketDataSource: FakeBasketDataSource(),
  deleteBasketDataSource: FakeDeleteBasketDataSource(),
);

AddToBasketBloc testAddToBasketBloc() =>
    AddToBasketBloc(addToBasketDataSource: FakeAddToBasketDataSource());

InvoiceSetupBloc testInvoiceSetupBloc() =>
    InvoiceSetupBloc(dataSource: FakeInvoiceSetupDataSource());

const _units = [
  ProductUnit(
    unitId: 1,
    unitArName: 'قطعة',
    unitEnName: 'Piece',
    unitValue: 1,
    sale: 12.5,
    retail: 12.5,
    billPrice: 12.5,
    wholePrice: 12.5,
    halfWholePrice: 12.5,
  ),
  ProductUnit(
    unitId: 2,
    unitArName: 'كرتونة كبيرة ٢٤ قطعة',
    unitEnName: 'Large carton of 24 pieces',
    unitValue: 24,
    sale: 280,
    retail: 280,
    billPrice: 280,
    wholePrice: 280,
    halfWholePrice: 280,
  ),
];

ItemModel _item(
  int id, {
  String ar = 'أرز',
  String en = 'Rice',
  double price = 12.5,
  double? after,
  num stock = 50,
  double? limit,
  List<ProductUnit> units = const [],
}) => const ItemModel.empty().copyWith(
  productId: id,
  barCode: 'B$id',
  productArName: ar,
  productEnName: en,
  price: price,
  priceAfterDiscount: after ?? price,
  stockQuantity: stock,
  customerQuantity: limit,
  units: units,
  unitArName: 'قطعة',
  unitEnName: 'Piece',
);

List<ItemModel> posSampleProducts({int copies = 1}) => [
  for (var c = 0; c < copies; c++)
    for (final p in _variants()) p.copyWith(productId: p.productId + 100 * c),
];

List<ItemModel> _variants() => [
  _item(1),
  _item(
    2,
    ar: 'زيت زيتون بكر ممتاز معصور على البارد عبوة زجاجية كبيرة',
    en: 'Extra virgin cold pressed olive oil, large glass bottle edition',
  ),
  _item(3, price: 12345.75, after: 9999.5),
  _item(4, price: 120, after: 99.5, limit: 3),
  _item(5, units: _units),
  _item(6, stock: 0),
];
