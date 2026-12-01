import 'package:equatable/equatable.dart';
import 'package:hive_flutter/adapters.dart';

import '../../features/new_invoice/new_invoice_imports.dart';

import 'product_unit.dart';

export 'product_unit.dart';

part 'item_model.g.dart';
part 'item_model_copy.dart';
part 'item_model_json.dart';
part 'item_model_pricing.dart';

@HiveType(typeId: 2)
enum BadgeType {
  @HiveField(0)
  offer,
  @HiveField(1)
  outOfStock,
  @HiveField(2)
  none,
}

@HiveType(typeId: 3)
class ItemModel extends Equatable {
  @HiveField(0)
  final String productCode;
  @HiveField(1)
  final String barCode;
  @HiveField(2)
  final String? colorArName;
  @HiveField(3)
  final String? colorEnName;
  @HiveField(4)
  final String? sizeName;
  @HiveField(5)
  final String? sizeEName;
  @HiveField(6)
  final String productArName;
  @HiveField(7)
  final String productEnName;
  @HiveField(8)
  final String categoryArName;
  @HiveField(12)
  final String categoryEnName;
  @HiveField(13)
  final String? productImage;
  @HiveField(14)
  final bool isFavorite;
  @HiveField(15)
  final double price;
  @HiveField(16)
  final num stockQuantity;
  @HiveField(17)
  final String? categoryId;
  @HiveField(18)
  final double priceAfterDiscount;
  @HiveField(19)
  final String registrationDate;
  @HiveField(20)
  final int productId;
  @HiveField(21)
  final String? description1;
  @HiveField(22)
  final String? description2;
  @HiveField(23)
  final String? description3;
  @HiveField(24)
  final String? description4;
  @HiveField(25)
  final String? description5;
  @HiveField(26)
  final String? description6;
  @HiveField(27)
  final String? description7;
  @HiveField(28)
  final String? description8;
  @HiveField(29)
  final String? description9;
  @HiveField(30)
  final String? description10;
  @HiveField(31)
  final String? defaultUnitArName;
  @HiveField(32)
  final String? defaultUnitEnName;
  @HiveField(33)
  final num? unitValue;
  @HiveField(34)
  final String? unitArName;
  @HiveField(35)
  final String? unitEnName;
  @HiveField(36)
  final String? brandID;
  @HiveField(37)
  final double? customerQuantity;
  @HiveField(38)
  final num salesQuantity;

  @HiveField(39)
  final double? lineDiscountPercent;

  final List<ProductUnit> units;

  const ItemModel({
    required this.productCode,
    required this.barCode,
    this.colorArName,
    this.colorEnName,
    this.sizeName,
    this.sizeEName,
    required this.productId,
    required this.productArName,
    required this.productEnName,
    required this.categoryArName,
    required this.categoryEnName,
    this.productImage,
    required this.isFavorite,
    required this.price,
    required this.priceAfterDiscount,
    required this.registrationDate,
    required this.stockQuantity,
    this.description1,
    this.description2,
    this.description3,
    this.description4,
    this.description5,
    this.description6,
    this.description7,
    this.description8,
    this.description9,
    this.description10,
    this.categoryId,
    this.defaultUnitEnName,
    this.defaultUnitArName,
    this.unitValue,
    this.unitEnName,
    this.unitArName,
    this.brandID,
    this.customerQuantity,
    this.salesQuantity = 0,
    this.units = const [],
    this.lineDiscountPercent,
  });

  const ItemModel.empty()
    : this(
        productCode: '',
        barCode: '',
        productId: 0,
        productArName: '',
        productEnName: '',
        categoryArName: '',
        categoryEnName: '',
        isFavorite: false,
        price: 0.0,
        priceAfterDiscount: 0.0,
        registrationDate: '',
        stockQuantity: 0,
        customerQuantity: 0.0,
      );

  factory ItemModel.fromJson(Map<String, dynamic> json) =>
      _itemModelFromJson(json);

  Map<String, dynamic> toJson() => _itemModelToJson(this);

  bool get isOutOfStock => (stockQuantity) <= 0;

  @override
  List<Object?> get props => [
    productCode,
    barCode,
    colorArName,
    colorEnName,
    sizeName,
    sizeEName,
    productArName,
    productEnName,
    categoryArName,
    categoryEnName,
    productImage,
    isFavorite,
    price,
    stockQuantity,
    categoryId,
    priceAfterDiscount,
    registrationDate,
    productId,
    description1,
    description2,
    description3,
    description4,
    description5,
    description6,
    description7,
    description8,
    description9,
    description10,
    defaultUnitArName,
    defaultUnitEnName,
    unitValue,
    unitArName,
    unitEnName,
    brandID,
    customerQuantity,
    salesQuantity,
    units,
    lineDiscountPercent,
  ];

  double get effectiveLineDiscountPercent =>
      (lineDiscountPercent ?? 0).clamp(0, 100).toDouble();

  double get offerSubtotal => _offerSubtotal(this);

  double get totalSplitPrice =>
      offerSubtotal * (1 - effectiveLineDiscountPercent / 100);

  List<CartItemModel> toCartItems({int startRowNumber = 1}) =>
      _toCartItems(this, startRowNumber);
}
