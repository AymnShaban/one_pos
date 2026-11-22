import 'dart:convert';

/// THE paper configuration (single source of truth for every print path).
///
/// Chosen and saved in the Invoice Designer as part of the [ReceiptTemplate]
/// (persisted by [name], so adding sizes never breaks saved layouts). Every
/// consumer — designer preview, the shared renderer, ESC/POS, PDF and the OS
/// print dialog — derives its geometry from these fields; nothing else defines
/// paper dimensions.
///
/// The receipt is always laid out at 8 dots per mm, so [dots] is both the
/// layout/raster width and ([contentWidthMm]) its physical printed width:
/// * roll paper (58/72/80 mm thermal): continuous, page height = content
///   height, no margins — the gap between [contentWidthMm] and
///   [paperWidthMm] is the print head's non-printable edge.
/// * sheet paper (A4 portrait): fixed [pageHeightMm], [marginMm] on every
///   side, long invoices continue on further pages.
enum ReceiptPaperWidth {
  mm58(384, paperWidthMm: 58),
  mm72(512, paperWidthMm: 72),
  mm80(576, paperWidthMm: 80),
  a4(1520, paperWidthMm: 210, pageHeightMm: 297, marginMm: 10);

  const ReceiptPaperWidth(
    this.dots, {
    required this.paperWidthMm,
    this.pageHeightMm,
    this.marginMm = 0,
  });

  /// Thermal heads are 203 dpi = 8 dots/mm; sheet layouts use the same scale
  /// so element font sizes keep the same physical size on every paper.
  static const double dotsPerMm = 8.0;

  /// Layout + raster width in dots (= printer head width for roll paper).
  final int dots;

  /// Physical paper (page) width.
  final double paperWidthMm;

  /// Fixed page height for sheet paper; null → roll (height follows content).
  final double? pageHeightMm;

  /// Page margin on every side (sheet paper).
  final double marginMm;

  bool get isRoll => pageHeightMm == null;

  /// Only roll paper can go to an ESC/POS thermal printer.
  bool get isThermal => isRoll;

  /// Printed width of the receipt content.
  double get contentWidthMm => dots / dotsPerMm;

  /// Raster capture scale: thermal must be 1:1 with the head; sheet paper is
  /// captured at 1.5× (≈300 dpi) for crisp office-printer output.
  double get rasterScale => isRoll ? 1.0 : 1.5;

  String get label => isRoll ? '${paperWidthMm.round()}mm' : 'A4';

  static ReceiptPaperWidth fromName(String? n) => values.firstWhere(
    (e) => e.name == n,
    orElse: () => ReceiptPaperWidth.mm80,
  );
}

enum ReceiptAlign { left, center, right }

/// Visual style the shared renderer applies to a whole template.
///
/// * [classic] — the original black, "Label: value" lines + products table.
///   Every template saved before [modern] existed decodes to this, so existing
///   custom designs print exactly as before.
/// * [modern] — the Default Invoice reference design (`design/` folder): split
///   label/value columns with muted labels, light dividers, two-line product
///   entries and wider side margins.
enum ReceiptStyle {
  classic,
  modern;

  static ReceiptStyle fromName(String? n) =>
      values.firstWhere((e) => e.name == n, orElse: () => ReceiptStyle.classic);
}

enum ReceiptElementType {
  companyLogo,
  companyName,
  companyTagline,
  companyAddress,
  companyPhone,
  companyEmail,
  taxNumber,
  commercialReg,
  invoiceTitle,
  invoiceNumber,
  invoiceDateTime,
  invoiceType,
  branch,
  cashier,
  customer,
  customerPhone,
  deliveryAddress,
  paymentMethod,
  orderStatus,
  productsTable,
  subtotal,
  discount,
  addition,
  total,
  paid,
  remaining,
  customText,
  divider,
  spacer,
  thankYou,
}

extension ReceiptElementTypeX on ReceiptElementType {
  bool get isCompanyConfig => index <= ReceiptElementType.commercialReg.index;

  bool get isInvoiceField =>
      index >= ReceiptElementType.invoiceTitle.index &&
      index <= ReceiptElementType.orderStatus.index;

  bool get isFinancial =>
      index >= ReceiptElementType.subtotal.index &&
      index <= ReceiptElementType.remaining.index;

  bool get isProducts => this == ReceiptElementType.productsTable;

  bool get isLogo => this == ReceiptElementType.companyLogo;

  bool get hasCustomText =>
      this == ReceiptElementType.customText ||
      this == ReceiptElementType.thankYou;

  bool get isDynamic => isInvoiceField || isFinancial || isProducts;
}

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

/// Vertical spacing between receipt elements ("Element spacing" setting).
///
/// Stored on the template as integer units in [ReceiptSpacing.min]..
/// [ReceiptSpacing.max]. [ReceiptSpacing.normal] (the default, and the value
/// every template saved before this setting existed decodes to) reproduces the
/// previous receipt exactly: the renderer scales every vertical gap by
/// `units / normal`, so `normal` → factor 1.0.
enum ReceiptSpacingPreset {
  compact(ReceiptSpacing.compact),
  normal(ReceiptSpacing.normal),
  relaxed(ReceiptSpacing.relaxed);

  const ReceiptSpacingPreset(this.units);
  final int units;

  /// The preset whose units equal [units], or null for a fine-tuned value.
  static ReceiptSpacingPreset? of(int units) {
    for (final p in values) {
      if (p.units == units) return p;
    }
    return null;
  }
}

class ReceiptSpacing {
  const ReceiptSpacing._();

  static const int min = 0;
  static const int max = 24;
  static const int compact = 3;
  static const int normal = 8;
  static const int relaxed = 14;

  static int clamp(int units) => units.clamp(min, max);

  /// Multiplier applied to every vertical gap (1.0 at [normal]).
  static double factor(int units) => clamp(units) / normal;
}

/// Result of decoding a saved template, with diagnostics. [error] is set
/// whenever the saved value could NOT be used (corrupt JSON, wrong shape,
/// nothing usable) — then the built-in default was substituted
/// ([usedDefault]). [warnings] lists recoverable problems (e.g. unknown
/// element types dropped) where the user's design itself was kept.
class ReceiptTemplateDecodeResult {
  final ReceiptTemplate template;
  final bool usedDefault;
  final String? error;
  final List<String> warnings;

  const ReceiptTemplateDecodeResult(
    this.template, {
    this.usedDefault = false,
    this.error,
    this.warnings = const [],
  });

  bool get hasError => error != null;
}

class ReceiptTemplate {
  static const int currentSchemaVersion = 2;

  final int schemaVersion;
  final String name;
  final ReceiptPaperWidth paperWidth;
  final ReceiptStyle style;
  final List<ReceiptRow> rows;

  /// Element spacing units, see [ReceiptSpacing]. Optional in the saved JSON
  /// (absent → [ReceiptSpacing.normal]); adding it is backward compatible in
  /// both directions, so the schema version did not need to change.
  final int elementSpacing;

  const ReceiptTemplate({
    this.schemaVersion = currentSchemaVersion,
    this.name = 'Default',
    this.paperWidth = ReceiptPaperWidth.mm80,
    this.style = ReceiptStyle.classic,
    this.rows = const [],
    this.elementSpacing = ReceiptSpacing.normal,
  });

  List<ReceiptElement> get elements => [for (final r in rows) ...r.elements];

  ReceiptTemplate copyWith({
    String? name,
    ReceiptPaperWidth? paperWidth,
    ReceiptStyle? style,
    List<ReceiptRow>? rows,
    int? elementSpacing,
  }) => ReceiptTemplate(
    schemaVersion: currentSchemaVersion,
    name: name ?? this.name,
    paperWidth: paperWidth ?? this.paperWidth,
    style: style ?? this.style,
    rows: rows ?? this.rows,
    elementSpacing: ReceiptSpacing.clamp(elementSpacing ?? this.elementSpacing),
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'name': name,
    'paperWidth': paperWidth.name,
    'style': style.name,
    'elementSpacing': elementSpacing,
    'rows': rows.map((r) => r.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  /// Decodes a saved template. Never throws; see [tryDecode] for diagnostics.
  static ReceiptTemplate decode(String? raw, {ReceiptPaperWidth? width}) =>
      tryDecode(raw, width: width).template;

  /// Decodes a saved template and reports what happened.
  ///
  /// * Nothing saved → default, no error (fresh install).
  /// * Old schemas (v0/v1 flat `elements`) are migrated, keeping the design.
  /// * A v2 save whose `rows` are unusable but that still carries a legacy
  ///   `elements` list is recovered from that list instead of being reset.
  /// * Only when nothing usable remains is the default substituted — and then
  ///   [ReceiptTemplateDecodeResult.error] says why, so callers log/surface it
  ///   instead of silently printing the default.
  static ReceiptTemplateDecodeResult tryDecode(
    String? raw, {
    ReceiptPaperWidth? width,
  }) {
    if (raw == null || raw.trim().isEmpty) {
      return ReceiptTemplateDecodeResult(defaultTemplate(width: width));
    }

    ReceiptTemplateDecodeResult fallback(String why) =>
        ReceiptTemplateDecodeResult(
          defaultTemplate(width: width),
          usedDefault: true,
          error: why,
        );

    final Object? parsed;
    try {
      parsed = jsonDecode(raw);
    } catch (e) {
      return fallback('Saved receipt layout is not valid JSON: $e');
    }
    if (parsed is! Map) {
      return fallback(
        'Saved receipt layout has the wrong shape '
        '(${parsed.runtimeType}, expected an object).',
      );
    }

    try {
      final j = Map<String, dynamic>.from(parsed);
      final warnings = <String>[];
      final version = (j['schemaVersion'] as num?)?.toInt() ?? 0;
      final name = j['name']?.toString() ?? 'Custom';
      final paper = ReceiptPaperWidth.fromName(j['paperWidth']?.toString());
      // Absent in templates saved before styles existed → classic (unchanged).
      final style = ReceiptStyle.fromName(j['style']?.toString());
      final spacing = ReceiptSpacing.clamp(
        (j['elementSpacing'] as num?)?.toInt() ?? ReceiptSpacing.normal,
      );

      final rawRows = j['rows'] is List ? j['rows'] as List : const [];
      final rawElements = j['elements'] is List
          ? j['elements'] as List
          : const [];

      var rows = <ReceiptRow>[];
      if (version >= 2) {
        rows = _decodeUniqueRows(rawRows);
        final dropped = _countUnknownElements(rawRows);
        if (dropped > 0) warnings.add('$dropped unknown element(s) dropped');
        final skipped = rawRows.length - rows.length;
        if (skipped > 0) {
          warnings.add('$skipped unreadable/empty row(s) skipped');
        }
      }
      if (version > currentSchemaVersion) {
        // Written by a newer app: keep its rows if this app can read them,
        // but never guess from a legacy list of an unknown format.
        if (rows.isEmpty) {
          return fallback(
            'Saved receipt layout uses schema v$version, newer than this app '
            '(v$currentSchemaVersion), and has no readable rows.',
          );
        }
        warnings.add('schema v$version is newer than this app');
      } else if (rows.isEmpty && rawElements.isNotEmpty) {
        // v0/v1 flat list, or a v2 save that still carries the legacy list.
        rows = migrateElements(_decodeElements(rawElements, warnings));
        if (version >= 2 && rows.isNotEmpty) {
          warnings.add('rows missing/unusable; recovered from legacy elements');
        }
      }

      if (rows.isEmpty) {
        return fallback(
          'Saved receipt layout (schema v$version) contains no usable '
          'rows/elements.',
        );
      }

      return ReceiptTemplateDecodeResult(
        ReceiptTemplate(
          name: name,
          paperWidth: paper,
          style: style,
          rows: rows,
          elementSpacing: spacing,
        ),
        warnings: warnings,
      );
    } catch (e) {
      return fallback('Saved receipt layout could not be read: $e');
    }
  }

  static List<ReceiptElement> _decodeElements(
    List raw,
    List<String> warnings,
  ) {
    final out = <ReceiptElement>[];
    var dropped = 0;
    for (final e in raw) {
      final el = e is Map
          ? ReceiptElement.fromJson(Map<String, dynamic>.from(e))
          : null;
      if (el == null) {
        dropped++;
      } else {
        out.add(el);
      }
    }
    if (dropped > 0) warnings.add('$dropped unknown element(s) dropped');
    return out;
  }

  static int _countUnknownElements(List rawRows) {
    var n = 0;
    for (final r in rawRows) {
      if (r is! Map || r['columns'] is! List) continue;
      for (final c in r['columns'] as List) {
        if (c is! Map || c['elements'] is! List) continue;
        for (final e in c['elements'] as List) {
          if (e is! Map ||
              ReceiptElement.fromJson(Map<String, dynamic>.from(e)) == null) {
            n++;
          }
        }
      }
    }
    return n;
  }

  static List<ReceiptRow> _decodeUniqueRows(List rawRows) {
    final rows = <ReceiptRow>[];
    final usedIds = <String>{};

    for (var i = 0; i < rawRows.length; i++) {
      final rawRow = rawRows[i];

      if (rawRow is! Map) continue;

      final ReceiptRow? parsed;
      try {
        parsed = ReceiptRow.fromJson(Map<String, dynamic>.from(rawRow));
      } catch (_) {
        continue; // one malformed row never discards the rest of the design
      }

      if (parsed == null || parsed.isEmpty) continue;

      var id = parsed.id.trim();

      if (id.isEmpty || usedIds.contains(id)) {
        id = 'row_recovered_$i';
      }

      var uniqueId = id;
      var suffix = 1;

      while (usedIds.contains(uniqueId)) {
        uniqueId = '${id}_$suffix';
        suffix++;
      }

      usedIds.add(uniqueId);

      rows.add(ReceiptRow(id: uniqueId, columns: parsed.columns));
    }

    return rows;
  }

  static List<ReceiptRow> migrateElements(List<ReceiptElement> elements) => [
    for (var i = 0; i < elements.length; i++)
      ReceiptRow.single('row_mig_${i}_${elements[i].id}', elements[i]),
  ];

  /// The built-in Default Invoice: a faithful reproduction of the reference
  /// design in `design/` (defaultInvoice.png + defaultInvoice.png_1.png).
  ///
  /// Top to bottom: logo, company name, company phone | invoice no., order
  /// date, customer, phone, delivery address | product entries | subtotal,
  /// (discount / addition when non-zero), final total, paid, (remaining when
  /// non-zero) | payment method, status | thank-you line. Rows with no real
  /// value are hidden by the renderer, so nothing is fabricated.
  ///
  /// Font sizes are in printer dots and were measured from the reference at
  /// 80mm (576 dots).
  static ReceiptTemplate defaultTemplate({ReceiptPaperWidth? width}) {
    ReceiptElement e(
      ReceiptElementType t, {
      ReceiptAlign align = ReceiptAlign.right,
      double size = 17,
      bool bold = false,
      double logoHeight = 64,
      String? id,
    }) => ReceiptElement(
      id: id ?? t.name,
      type: t,
      align: align,
      fontSize: size,
      bold: bold,
      logoHeight: logoHeight,
    );

    return ReceiptTemplate(
      name: 'Default',
      paperWidth: width ?? ReceiptPaperWidth.mm80,
      style: ReceiptStyle.modern,
      rows: migrateElements([
        e(
          ReceiptElementType.companyLogo,
          align: ReceiptAlign.center,
          logoHeight: 132,
        ),
        e(
          ReceiptElementType.companyName,
          align: ReceiptAlign.center,
          size: 28,
          bold: true,
        ),
        e(
          ReceiptElementType.companyPhone,
          align: ReceiptAlign.center,
          size: 15,
        ),
        e(ReceiptElementType.divider, id: 'divider_header'),
        e(ReceiptElementType.invoiceNumber),
        e(ReceiptElementType.invoiceDateTime),
        e(ReceiptElementType.customer),
        e(ReceiptElementType.customerPhone),
        e(ReceiptElementType.deliveryAddress),
        e(ReceiptElementType.divider, id: 'divider_info'),
        e(ReceiptElementType.productsTable, size: 18),
        e(ReceiptElementType.divider, id: 'divider_items'),
        e(ReceiptElementType.subtotal),
        e(ReceiptElementType.discount),
        e(ReceiptElementType.addition),
        e(ReceiptElementType.total, size: 26, bold: true),
        e(ReceiptElementType.paid),
        e(ReceiptElementType.remaining),
        e(ReceiptElementType.divider, id: 'divider_totals'),
        e(ReceiptElementType.paymentMethod),
        e(ReceiptElementType.orderStatus),
        e(ReceiptElementType.thankYou, align: ReceiptAlign.center),
      ]),
    );
  }
}
