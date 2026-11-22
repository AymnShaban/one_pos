import 'package:equatable/equatable.dart';
import 'package:hive_flutter/adapters.dart';

import '../../feature/main/new_invoice/new_invoice_imports.dart';

part 'item_model.g.dart';

/// One row from `product_UnitsandPrices` — a single sellable unit of a
/// product with its own prices (and optionally its own barcode, paired
/// positionally with the top-level `barcodeUnit1..4` fields). Not Hive-
/// persisted: when a unit is selected at the catalogue layer, its values
/// are baked into the basket line's legacy fields via `ItemModel.copyWith`
/// before dispatch, so basket persistence is unaffected.
class ProductUnit extends Equatable {
  final int unitId;
  final String unitArName;
  final String unitEnName;
  final num unitValue;
  final double sale;
  final double retail;
  final double billPrice;
  final double wholePrice;
  final double halfWholePrice;
  final String? barcode;

  const ProductUnit({
    required this.unitId,
    required this.unitArName,
    required this.unitEnName,
    required this.unitValue,
    required this.sale,
    required this.retail,
    required this.billPrice,
    required this.wholePrice,
    required this.halfWholePrice,
    this.barcode,
  });

  factory ProductUnit.fromJson(
    Map<String, dynamic> json, {
    String? barcode,
  }) {
    double d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;
    return ProductUnit(
      unitId: (json['unitID'] as num?)?.toInt() ?? 0,
      unitArName: json['unitName'] as String? ?? '',
      unitEnName: json['unitEnName'] as String? ?? '',
      unitValue: (json['unitVal'] as num?) ?? 1,
      sale: d(json['sale']),
      retail: d(json['retail']),
      billPrice: d(json['billPrice']),
      wholePrice: d(json['whole']),
      halfWholePrice: d(json['halfWhole']),
      barcode: (barcode != null && barcode.isNotEmpty) ? barcode : null,
    );
  }

  /// "Price to apply" for this unit. `billPrice` wins when set; `sale`
  /// covers products that haven't been priced through the bill engine yet.
  double get effectivePrice => billPrice > 0 ? billPrice : sale;

  @override
  List<Object?> get props => [unitId, unitValue, billPrice, sale, retail];
}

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

  /// Manual line discount entered by the cashier, in percent (0–100).
  /// Kept separate from the server offer ([priceAfterDiscount]) so a 100%
  /// discount really totals zero (POS-010). Null = no manual discount.
  @HiveField(39)
  final double? lineDiscountPercent;

  /// Sellable units derived from `product_UnitsandPrices`. Non-persisted —
  /// the chosen unit's values are baked into the legacy price/unit/barcode
  /// fields before the basket dispatch, so this list doesn't need to
  /// survive a Hive round-trip.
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
      : productCode = '',
        barCode = '',
        colorArName = null,
        colorEnName = null,
        sizeName = null,
        sizeEName = null,
        productId = 0,
        productArName = '',
        productEnName = '',
        categoryArName = '',
        categoryEnName = '',
        productImage = null,
        isFavorite = false,
        price = 0.0,
        priceAfterDiscount = 0.0,
        registrationDate = '',
        stockQuantity = 0,
        description1 = null,
        description2 = null,
        description3 = null,
        description4 = null,
        description5 = null,
        description6 = null,
        description7 = null,
        description8 = null,
        description9 = null,
        description10 = null,
        categoryId = null,
        defaultUnitArName = null,
        defaultUnitEnName = null,
        unitValue = null,
        unitArName = null,
        unitEnName = null,
        customerQuantity = 0.0,
        salesQuantity = 0,
        brandID = null,
        units = const [],
        lineDiscountPercent = null;


  factory ItemModel.fromJson(Map<String, dynamic> json) {
    // `/api/Product/getProducts` returns the same field set the old
    // PascalCase response had, just camelCased. Top-level unit name/value
    // are missing; the first row of `product_UnitsandPrices` carries them
    // when present.
    final unitsRaw = json['product_UnitsandPrices'];
    final List<ProductUnit> parsedUnits = [];
    if (unitsRaw is List) {
      for (var i = 0; i < unitsRaw.length; i++) {
        final row = unitsRaw[i];
        if (row is Map) {
          // Per-unit barcode lives at the top level, paired positionally
          // (1-indexed) with the units array. Falls back to `null` when
          // the slot is empty so the widget can use the main `barCode`.
          final bc = json['barcodeUnit${i + 1}'] as String?;
          parsedUnits.add(ProductUnit.fromJson(
            Map<String, dynamic>.from(row),
            barcode: bc,
          ));
        }
      }
    }
    final firstUnit = parsedUnits.isNotEmpty ? parsedUnits.first : null;
    // Minimal `/api/Product/by-barcode/{barcode}` payload uses the short
    // key set (`id`, `mtName`, `mteName`, `barcode`, `sale`, `qty`). We
    // fall back to those so the same factory parses both shapes.
    return ItemModel(
      productCode: (json['productCode'] ?? '').toString(),
      productId: json['productID'] as int? ?? json['id'] as int? ?? 0,
      barCode: (json['barCode'] ?? json['barcode'] ?? '').toString(),
      colorArName: json['colorArName'] as String?,
      colorEnName: json['colorEnName'] as String?,
      sizeName: json['sizeName'] as String?,
      sizeEName: json['sizeEName'] as String?,
      productArName:
          json['productArName'] as String? ?? json['mtName'] as String? ?? '',
      productEnName:
          json['productEnName'] as String? ?? json['mteName'] as String? ?? '',
      categoryArName: json['categoryArName'] as String? ?? '',
      categoryEnName: json['categoryEnName'] as String? ?? '',
      categoryId: json['categoryId']?.toString(),
      productImage: json['productcImage'] as String? ?? '',
      isFavorite: (json['isFavorite'] as num? ?? 0) == 1,
      price: (json['price'] as num?)?.toDouble() ??
          (json['sale'] as num?)?.toDouble() ??
          0.0,
      priceAfterDiscount: (json['priceAfterDiscount'] as num?)?.toDouble() ??
          (json['sale'] as num?)?.toDouble() ??
          0.0,
      stockQuantity:
          (json['stockQuantity'] as num?) ?? (json['qty'] as num?) ?? 0,
      registrationDate: json['registerationDate'] as String? ?? '',
      description1: json['description1'] as String?,
      description2: json['description2'] as String?,
      description3: json['description3'] as String?,
      description4: json['description4'] as String?,
      description5: json['description5'] as String?,
      description6: json['description6'] as String?,
      description7: json['description7'] as String?,
      description8: json['description8'] as String?,
      description9: json['description9'] as String?,
      description10: json['description10'] as String?,
      defaultUnitArName: json['defaultUnitArName'] as String?,
      defaultUnitEnName: json['defaultUnitEnName'] as String?,
      unitValue: firstUnit?.unitValue,
      unitArName: firstUnit?.unitArName,
      unitEnName: firstUnit?.unitEnName,
      brandID: json['brandID']?.toString(),
      customerQuantity: (json['customerQuantity'] as num?)?.toDouble() ?? 0.0,
      salesQuantity: (json['salesQuantity'] as num?) ?? 0,
      units: parsedUnits,
    );
  }

  ItemModel copyWith({
    String? productCode,
    String? barCode,
    String? colorArName,
    String? colorEnName,
    String? sizeName,
    String? sizeEName,
    int? productId,
    String? productArName,
    String? productEnName,
    String? categoryArName,
    String? categoryEnName,
    String? productImage,
    bool? isFavorite,
    double? price,
    double? priceAfterDiscount,
    String? registrationDate,
    num? stockQuantity,
    String? description1,
    String? description2,
    String? description3,
    String? description4,
    String? description5,
    String? description6,
    String? description7,
    String? description8,
    String? description9,
    String? description10,
    String? categoryId,
    String? defaultUnitArName,
    String? defaultUnitEnName,
    num? unitValue,
    String? unitArName,
    String? unitEnName,
    String? brandID,
    double? customerQuantity,
    num? salesQuantity,
    List<ProductUnit>? units,
    double? lineDiscountPercent,
    bool clearLineDiscount = false,
  }) {
    return ItemModel(
      productCode: productCode ?? this.productCode,
      barCode: barCode ?? this.barCode,
      colorArName: colorArName ?? this.colorArName,
      colorEnName: colorEnName ?? this.colorEnName,
      sizeName: sizeName ?? this.sizeName,
      sizeEName: sizeEName ?? this.sizeEName,
      productId: productId ?? this.productId,
      productArName: productArName ?? this.productArName,
      productEnName: productEnName ?? this.productEnName,
      categoryArName: categoryArName ?? this.categoryArName,
      categoryEnName: categoryEnName ?? this.categoryEnName,
      productImage: productImage ?? this.productImage,
      isFavorite: isFavorite ?? this.isFavorite,
      price: price ?? this.price,
      priceAfterDiscount: priceAfterDiscount ?? this.priceAfterDiscount,
      registrationDate: registrationDate ?? this.registrationDate,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      description1: description1 ?? this.description1,
      description2: description2 ?? this.description2,
      description3: description3 ?? this.description3,
      description4: description4 ?? this.description4,
      description5: description5 ?? this.description5,
      description6: description6 ?? this.description6,
      description7: description7 ?? this.description7,
      description8: description8 ?? this.description8,
      description9: description9 ?? this.description9,
      description10: description10 ?? this.description10,
      categoryId: categoryId ?? this.categoryId,
      defaultUnitArName: defaultUnitArName ?? this.defaultUnitArName,
      defaultUnitEnName: defaultUnitEnName ?? this.defaultUnitEnName,
      unitValue: unitValue ?? this.unitValue,
      unitArName: unitArName ?? this.unitArName,
      unitEnName: unitEnName ?? this.unitEnName,
      brandID: brandID ?? this.brandID,
      customerQuantity: customerQuantity ?? this.customerQuantity,
      salesQuantity: salesQuantity ?? this.salesQuantity,
      units: units ?? this.units,
      lineDiscountPercent: clearLineDiscount
          ? null
          : (lineDiscountPercent ?? this.lineDiscountPercent),
    );
  }

  String displayInfo() {
    return '''
ProductID: $productId
ProductCode: $productCode
BarCode: $barCode
ProductArName: $productArName
ProductEnName: $productEnName
CategoryArName: $categoryArName
CategoryEnName: $categoryEnName
ColorArName: $colorArName
ColorEnName: $colorEnName
SizeName: $sizeName
SizeEName: $sizeEName
StockQuantity: $stockQuantity
Price: $price
PriceAfterDiscount: $priceAfterDiscount
IsFavorite: $isFavorite
ProductImage: $productImage
RegistrationDate: $registrationDate
Descriptions: [$description1, $description2, $description3, $description4, $description5, $description6, $description7, $description8, $description9, $description10]
DefaultUnitArName: $defaultUnitArName
DefaultUnitEnName: $defaultUnitEnName
UnitValue: $unitValue
UnitArName: $unitArName
UnitEnName: $unitEnName
BrandID: $brandID
CustomerQuantity: $customerQuantity
SalesQuantity: $salesQuantity
''';
  }

  Map<String, dynamic> toJson() {
    return {
      'ProductCode': productCode,
      'ProductID': productId,
      'BarCode': barCode,
      'ColorArName': colorArName,
      'ColorEnName': colorEnName,
      'SizeName': sizeName,
      'SizeEName': sizeEName,
      'ProductArName': productArName,
      'ProductEnName': productEnName,
      'CategoryArName': categoryArName,
      'CategoryEnName': categoryEnName,
      'ProductcImage': productImage,
      'IsFavorite': isFavorite ? 1 : 0, // تحويل bool إلى int
      'Price': price,
      'PriceAfterDiscount': priceAfterDiscount,
      'StockQuantity': stockQuantity,
      'RegisterationDate': registrationDate,
      'CategoryId': categoryId,
      'Description1': description1,
      'Description2': description2,
      'Description3': description3,
      'Description4': description4,
      'Description5': description5,
      'Description6': description6,
      'Description7': description7,
      'Description8': description8,
      'Description9': description9,
      'Description10': description10,
      'DefaultUnitArName': defaultUnitArName,
      'DefaultUnitEnName': defaultUnitEnName,
      'UnitValue': unitValue,
      'UnitArName': unitArName,
      'UnitEnName': unitEnName,
      'BrandID': brandID,
      'CustomerQuantity': customerQuantity,
      'SalesQuantity': salesQuantity,
    };
  }

  bool get isOutOfStock => (stockQuantity) <= 0;

  double? get offerPercentage {
    if (price > 0 && priceAfterDiscount < price) {
      final discount = price - priceAfterDiscount;
      final percentage = (discount / price) * 100;
      return percentage.roundToDouble();
    }
    return null;
  }

  BadgeType get initialBadgeType {
    if (isOutOfStock) {
      return BadgeType.outOfStock;
    } else if (offerPercentage != null && offerPercentage! > 0) {
      return BadgeType.offer;
    } else {
      return BadgeType.none;
    }
  }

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

  /// True when the server offer price applies only to the first
  /// [customerQuantity] units (the rest is charged at [price]).
  bool get _hasLimitedOffer =>
      priceAfterDiscount > 0 &&
      priceAfterDiscount < price &&
      (customerQuantity ?? 0) > 0;

  /// The unit price used when there is no limited offer: the offer/second-unit
  /// price when set, otherwise the base price.
  double get _flatUnitPrice => priceAfterDiscount > 0 ? priceAfterDiscount : price;

  /// Manual line discount clamped to [0, 100].
  double get effectiveLineDiscountPercent =>
      (lineDiscountPercent ?? 0).clamp(0, 100).toDouble();

  /// Line total before the manual discount (offer rules applied).
  double get offerSubtotal {
    if (_hasLimitedOffer) {
      final discountLimit = customerQuantity ?? 0;
      final discountQty = salesQuantity > discountLimit
          ? discountLimit
          : salesQuantity.toDouble();
      final normalQty = salesQuantity - discountQty;
      return (discountQty * priceAfterDiscount) + (normalQty * price);
    }
    return _flatUnitPrice * salesQuantity;
  }

  /// Line total charged to the customer: offer rules, then the manual line
  /// discount. A 100% line discount gives 0 (POS-010).
  double get totalSplitPrice =>
      offerSubtotal * (1 - effectiveLineDiscountPercent / 100);

  /// Invoice rows for this basket line (POS-001).
  ///
  /// With a quantity-limited offer the line is sent as two rows — the offer
  /// quantity at the offer price and the remainder at the base price — so the
  /// sum of the rows equals [totalSplitPrice] (the header total). Every row
  /// carries the manual line discount in the existing discountPercent field.
  List<CartItemModel> toCartItems({int startRowNumber = 1}) {
    CartItemModel row(num qty, double unitPrice, int rowNumber) => CartItemModel(
          productId: productId,
          productArName: productArName,
          productEnName: productEnName,
          defaultUnitName: defaultUnitArName ?? '',
          price: unitPrice,
          stockQuantity: stockQuantity,
          quantity: qty,
          discountPercent: effectiveLineDiscountPercent,
          rowNumber: rowNumber,
        );

    if (_hasLimitedOffer) {
      final limit = customerQuantity ?? 0;
      if (salesQuantity > limit) {
        return [
          row(limit, priceAfterDiscount, startRowNumber),
          row(salesQuantity - limit, price, startRowNumber + 1),
        ];
      }
      return [row(salesQuantity, priceAfterDiscount, startRowNumber)];
    }
    return [row(salesQuantity, _flatUnitPrice, startRowNumber)];
  }

  /// Single-row mapping kept for the legacy (unused) CreateInvoiceFromSales
  /// path. Prefer [toCartItems], which reconciles with the header total.
  CartItemModel toCartItem({int rowNumber = 1}) =>
      toCartItems(startRowNumber: rowNumber).first;
}
