part of 'item_model.dart';

ItemModel _itemModelFromJson(Map<String, dynamic> json) {
  final unitsRaw = json['product_UnitsandPrices'];
  final List<ProductUnit> parsedUnits = [];
  if (unitsRaw is List) {
    for (var i = 0; i < unitsRaw.length; i++) {
      final row = unitsRaw[i];
      if (row is Map) {
        final bc = json['barcodeUnit${i + 1}'] as String?;
        parsedUnits.add(
          ProductUnit.fromJson(Map<String, dynamic>.from(row), barcode: bc),
        );
      }
    }
  }
  final firstUnit = parsedUnits.isNotEmpty ? parsedUnits.first : null;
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
    price:
        (json['price'] as num?)?.toDouble() ??
        (json['sale'] as num?)?.toDouble() ??
        0.0,
    priceAfterDiscount:
        (json['priceAfterDiscount'] as num?)?.toDouble() ??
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

Map<String, dynamic> _itemModelToJson(ItemModel m) {
  return {
    'ProductCode': m.productCode,
    'ProductID': m.productId,
    'BarCode': m.barCode,
    'ColorArName': m.colorArName,
    'ColorEnName': m.colorEnName,
    'SizeName': m.sizeName,
    'SizeEName': m.sizeEName,
    'ProductArName': m.productArName,
    'ProductEnName': m.productEnName,
    'CategoryArName': m.categoryArName,
    'CategoryEnName': m.categoryEnName,
    'ProductcImage': m.productImage,
    'IsFavorite': m.isFavorite ? 1 : 0,
    'Price': m.price,
    'PriceAfterDiscount': m.priceAfterDiscount,
    'StockQuantity': m.stockQuantity,
    'RegisterationDate': m.registrationDate,
    'CategoryId': m.categoryId,
    'Description1': m.description1,
    'Description2': m.description2,
    'Description3': m.description3,
    'Description4': m.description4,
    'Description5': m.description5,
    'Description6': m.description6,
    'Description7': m.description7,
    'Description8': m.description8,
    'Description9': m.description9,
    'Description10': m.description10,
    'DefaultUnitArName': m.defaultUnitArName,
    'DefaultUnitEnName': m.defaultUnitEnName,
    'UnitValue': m.unitValue,
    'UnitArName': m.unitArName,
    'UnitEnName': m.unitEnName,
    'BrandID': m.brandID,
    'CustomerQuantity': m.customerQuantity,
    'SalesQuantity': m.salesQuantity,
  };
}
