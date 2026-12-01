import 'receipt_enums.dart';

class ReceiptElement {
  final String id;
  final ReceiptElementType type;
  final bool visible;
  final ReceiptAlign align;
  final double fontSize;
  final bool bold;
  final String customText;
  final double logoHeight;
  final int spacing;

  const ReceiptElement({
    required this.id,
    required this.type,
    this.visible = true,
    this.align = ReceiptAlign.center,
    this.fontSize = 12,
    this.bold = false,
    this.customText = '',
    this.logoHeight = 64,
    this.spacing = 1,
  });

  ReceiptElement copyWith({
    bool? visible,
    ReceiptAlign? align,
    double? fontSize,
    bool? bold,
    String? customText,
    double? logoHeight,
    int? spacing,
  }) => ReceiptElement(
    id: id,
    type: type,
    visible: visible ?? this.visible,
    align: align ?? this.align,
    fontSize: fontSize ?? this.fontSize,
    bold: bold ?? this.bold,
    customText: customText ?? this.customText,
    logoHeight: logoHeight ?? this.logoHeight,
    spacing: spacing ?? this.spacing,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'visible': visible,
    'align': align.name,
    'fontSize': fontSize,
    'bold': bold,
    'customText': customText,
    'logoHeight': logoHeight,
    'spacing': spacing,
  };

  static ReceiptElement? fromJson(Map<String, dynamic> j) {
    final type = ReceiptElementType.values
        .where((e) => e.name == j['type'])
        .cast<ReceiptElementType?>()
        .firstWhere((_) => true, orElse: () => null);

    if (type == null) return null;

    return ReceiptElement(
      id: j['id']?.toString() ?? type.name,
      type: type,
      visible: j['visible'] as bool? ?? true,
      align: ReceiptAlign.values.firstWhere(
        (a) => a.name == j['align'],
        orElse: () => ReceiptAlign.center,
      ),
      fontSize: (j['fontSize'] as num?)?.toDouble() ?? 12,
      bold: j['bold'] as bool? ?? false,
      customText: j['customText']?.toString() ?? '',
      logoHeight: (j['logoHeight'] as num?)?.toDouble() ?? 64,
      spacing: (j['spacing'] as num?)?.toInt() ?? 1,
    );
  }
}

class ReceiptColumn {
  final int flex;
  final List<ReceiptElement> elements;

  const ReceiptColumn({this.flex = 1, this.elements = const []});

  ReceiptColumn copyWith({int? flex, List<ReceiptElement>? elements}) =>
      ReceiptColumn(
        flex: (flex ?? this.flex).clamp(1, 100),
        elements: elements ?? this.elements,
      );

  Map<String, dynamic> toJson() => {
    'flex': flex,
    'elements': elements.map((e) => e.toJson()).toList(),
  };

  static ReceiptColumn fromJson(Map<String, dynamic> j) => ReceiptColumn(
    flex: ((j['flex'] as num?)?.toInt() ?? 1).clamp(1, 100),
    elements: (j['elements'] is List ? j['elements'] as List : const [])
        .whereType<Map>()
        .map((e) => ReceiptElement.fromJson(Map<String, dynamic>.from(e)))
        .whereType<ReceiptElement>()
        .toList(),
  );
}

class ReceiptRow {
  final String id;
  final List<ReceiptColumn> columns;

  const ReceiptRow({required this.id, this.columns = const []});

  factory ReceiptRow.single(String id, ReceiptElement element) => ReceiptRow(
    id: id,
    columns: [
      ReceiptColumn(elements: [element]),
    ],
  );

  List<ReceiptElement> get elements => [for (final c in columns) ...c.elements];

  bool get isEmpty => elements.isEmpty;

  ReceiptRow copyWith({List<ReceiptColumn>? columns}) =>
      ReceiptRow(id: id, columns: columns ?? this.columns);

  Map<String, dynamic> toJson() => {
    'id': id,
    'columns': columns.map((c) => c.toJson()).toList(),
  };

  static ReceiptRow? fromJson(Map<String, dynamic> j) {
    final cols = (j['columns'] is List ? j['columns'] as List : const [])
        .whereType<Map>()
        .map((c) => ReceiptColumn.fromJson(Map<String, dynamic>.from(c)))
        .toList();

    if (cols.isEmpty) return null;

    final id = j['id']?.toString().trim();

    return ReceiptRow(
      id: id == null || id.isEmpty
          ? 'row_${DateTime.now().microsecondsSinceEpoch}'
          : id,
      columns: cols,
    );
  }
}
