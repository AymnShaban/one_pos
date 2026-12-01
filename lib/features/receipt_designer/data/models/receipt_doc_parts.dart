import 'receipt_template.dart';

enum ReceiptDocKind { logo, divider, spacer, products, keyValue, text }

class ReceiptDocLine {
  final String name;
  final String qty;

  final String price;

  final String total;

  final String detail;

  final String unit;

  final String discount;

  const ReceiptDocLine({
    required this.name,
    required this.qty,
    required this.price,
    required this.total,
    required this.detail,
    this.unit = '',
    this.discount = '',
  });

  Map<String, Object?> toJson() => {
    'name': name,
    'qty': qty,
    'price': price,
    'total': total,
    'detail': detail,
  };
}

class ReceiptDocProducts {
  final String colItem;
  final String colQty;
  final String colPrice;
  final String colTotal;
  final bool currencyInline;
  final List<ReceiptDocLine> lines;

  final String discountLabel;

  const ReceiptDocProducts({
    required this.colItem,
    required this.colQty,
    required this.colPrice,
    required this.colTotal,
    required this.currencyInline,
    required this.lines,
    this.discountLabel = '',
  });

  Map<String, Object?> toJson() => {
    'headers': [colItem, colQty, colPrice, colTotal],
    'currencyInline': currencyInline,
    'lines': [for (final l in lines) l.toJson()],
  };
}

class ReceiptDocItem {
  final ReceiptElement element;
  final ReceiptDocKind kind;

  final String label;

  final String value;

  final bool ltrValue;

  final bool money;

  final String logoPath;

  final String logoAsset;
  final double spacerHeight;
  final ReceiptDocProducts? products;

  const ReceiptDocItem({
    required this.element,
    required this.kind,
    this.label = '',
    this.value = '',
    this.ltrValue = false,
    this.money = false,
    this.logoPath = '',
    this.logoAsset = '',
    this.spacerHeight = 0,
    this.products,
  });

  String get id => element.id;
  ReceiptElementType get type => element.type;

  Map<String, Object?> toJson() => {
    'id': element.id,
    'type': element.type.name,
    'kind': kind.name,
    'align': element.align.name,
    'fontSize': element.fontSize,
    'bold': element.bold,
    if (kind == ReceiptDocKind.keyValue) 'label': label,
    if (value.isNotEmpty) 'value': value,
    if (ltrValue) 'ltr': true,
    if (money) 'money': true,
    if (kind == ReceiptDocKind.logo) 'logo': logoPath,
    if (logoAsset.isNotEmpty) 'logoAsset': logoAsset,
    if (kind == ReceiptDocKind.logo) 'logoHeight': element.logoHeight,
    if (kind == ReceiptDocKind.spacer) 'spacer': spacerHeight,
    if (products != null) 'products': products!.toJson(),
  };
}

class ReceiptDocColumn {
  final int flex;
  final List<ReceiptDocItem> items;

  const ReceiptDocColumn({required this.flex, required this.items});

  Map<String, Object?> toJson() => {
    'flex': flex,
    'items': [for (final i in items) i.toJson()],
  };
}

class ReceiptDocRow {
  final String id;

  final List<ReceiptDocColumn> columns;

  const ReceiptDocRow({required this.id, required this.columns});

  bool get isMultiColumn => columns.length > 1;

  Map<String, Object?> toJson() => {
    'id': id,
    'columns': [for (final c in columns) c.toJson()],
  };
}
