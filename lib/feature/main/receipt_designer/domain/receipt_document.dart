import 'dart:io';

import '../data/models/receipt_render_data.dart';
import '../data/models/receipt_template.dart';
import 'receipt_branding.dart';

/// What kind of block a [ReceiptDocItem] renders as.
enum ReceiptDocKind { logo, divider, spacer, products, keyValue, text }

/// One product line, already formatted for the active style/paper.
class ReceiptDocLine {
  final String name;
  final String qty;

  /// Unit price (bare amount — the currency is in the header/total, see
  /// [ReceiptDocProducts.currencyInline]).
  final String price;

  /// Line total: "amount currency" when [ReceiptDocProducts.currencyInline],
  /// else the bare amount.
  final String total;

  /// Modern style's muted "qty × price • unit" detail line.
  final String detail;

  const ReceiptDocLine({
    required this.name,
    required this.qty,
    required this.price,
    required this.total,
    required this.detail,
  });

  Map<String, Object?> toJson() => {
    'name': name,
    'qty': qty,
    'price': price,
    'total': total,
    'detail': detail,
  };
}

/// The products block: localized headers + formatted lines.
///
/// Currency in the table (Problem 3): the grand total and every financial
/// line always carry the currency. Inside the products table, a line total
/// gets "amount currency" only when the paper is wide enough
/// ([currencyInline], ≥ 72 mm / 512 dots); on 58 mm the currency moves into
/// the Price/Total column headers ("Total (KWD)") so the four columns stay
/// aligned and every number fits on one line.
class ReceiptDocProducts {
  final String colItem;
  final String colQty;
  final String colPrice;
  final String colTotal;
  final bool currencyInline;
  final List<ReceiptDocLine> lines;

  const ReceiptDocProducts({
    required this.colItem,
    required this.colQty,
    required this.colPrice,
    required this.colTotal,
    required this.currencyInline,
    required this.lines,
  });

  Map<String, Object?> toJson() => {
    'headers': [colItem, colQty, colPrice, colTotal],
    'currencyInline': currencyInline,
    'lines': [for (final l in lines) l.toJson()],
  };
}

/// One visible element with everything resolved: the renderer only draws.
class ReceiptDocItem {
  final ReceiptElement element;
  final ReceiptDocKind kind;

  /// Key/value label (may be empty) — [ReceiptDocKind.keyValue] only.
  final String label;

  /// The text / key-value value. Money values are "amount currency".
  final String value;

  /// Lay [value] out left-to-right (numbers, dates, money) so bidi can never
  /// reorder signs or move the currency in front of the amount.
  final bool ltrValue;

  /// [value] is a money amount.
  final bool money;

  final String logoPath;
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

  /// Every column of the saved row, in saved order (a column with nothing
  /// visible stays as an empty slot so the other columns keep their width).
  final List<ReceiptDocColumn> columns;

  const ReceiptDocRow({required this.id, required this.columns});

  bool get isMultiColumn => columns.length > 1;

  Map<String, Object?> toJson() => {
    'id': id,
    'columns': [for (final c in columns) c.toJson()],
  };
}

/// THE logical receipt — the single intermediate representation that both
/// the designer preview and the printer render from (`TemplateReceiptView`
/// draws it; the print path rasterizes that drawing to ESC/POS / PDF).
///
/// Built only by [ReceiptDocument.build] from (saved template + data + paper
/// width), so "what you preview is what prints" is a property of one pure
/// function, testable without widgets.
class ReceiptDocument {
  final ReceiptStyle style;
  final int widthDots;
  final ReceiptPaperWidth paperWidth;

  /// Element spacing units ([ReceiptSpacing]); [spacingFactor] scales gaps.
  final int elementSpacing;

  /// Visible rows in saved order (rows with nothing visible are omitted).
  final List<ReceiptDocRow> rows;

  /// Mandatory TheOne branding — always printed, always last, not part of
  /// [rows] so no template can hide, move or remove it.
  final List<String> footer;

  const ReceiptDocument({
    required this.style,
    required this.widthDots,
    required this.paperWidth,
    required this.elementSpacing,
    required this.rows,
    this.footer = ReceiptBranding.lines,
  });

  double get spacingFactor => ReceiptSpacing.factor(elementSpacing);

  /// Narrow paper (58 mm class): currency moves to the table headers.
  static bool currencyInlineFor(int widthDots) => widthDots >= 512;

  Iterable<ReceiptDocItem> get items sync* {
    for (final r in rows) {
      for (final c in r.columns) {
        yield* c.items;
      }
    }
  }

  Map<String, Object?> toJson() => {
    'style': style.name,
    'widthDots': widthDots,
    'paperWidth': paperWidth.name,
    'elementSpacing': elementSpacing,
    'rows': [for (final r in rows) r.toJson()],
    'footer': footer,
  };

  static ReceiptDocument build(
    ReceiptTemplate template,
    ReceiptRenderData data, {
    int? widthDots,
    bool isAr = true,
    bool Function(String path)? fileExists,
  }) {
    final width = widthDots ?? template.paperWidth.dots;
    final b = _Builder(
      template.style,
      data,
      width,
      isAr,
      fileExists ?? (p) => File(p).existsSync(),
    );
    final rows = <ReceiptDocRow>[];
    for (final row in template.rows) {
      final cols = [
        for (final col in row.columns)
          ReceiptDocColumn(
            flex: col.flex,
            items: [
              for (final el in col.elements)
                if (el.visible) ?b.item(el),
            ],
          ),
      ];
      if (cols.every((c) => c.items.isEmpty)) continue;
      rows.add(ReceiptDocRow(id: row.id, columns: cols));
    }
    return ReceiptDocument(
      style: template.style,
      widthDots: width,
      paperWidth: template.paperWidth,
      elementSpacing: template.elementSpacing,
      rows: rows,
    );
  }
}

class _Builder {
  _Builder(this.style, this.data, this.widthDots, this.isAr, this.fileExists);

  final ReceiptStyle style;
  final ReceiptRenderData data;
  final int widthDots;
  final bool isAr;
  final bool Function(String path) fileExists;

  bool get modern => style == ReceiptStyle.modern;

  ReceiptDocItem? item(ReceiptElement el) {
    final t = el.type;

    if (t == ReceiptElementType.companyLogo) {
      final path = data.company.logoPath;
      if (path.isEmpty || !fileExists(path)) return null;
      return ReceiptDocItem(
        element: el,
        kind: ReceiptDocKind.logo,
        logoPath: path,
      );
    }
    if (t == ReceiptElementType.divider) {
      return ReceiptDocItem(element: el, kind: ReceiptDocKind.divider);
    }
    if (t == ReceiptElementType.spacer) {
      // User-set explicit gap: NOT scaled by element spacing.
      return ReceiptDocItem(
        element: el,
        kind: ReceiptDocKind.spacer,
        spacerHeight: el.spacing.clamp(0, 10) * 6.0,
      );
    }
    if (t == ReceiptElementType.productsTable) {
      if (data.items.isEmpty) return null;
      return ReceiptDocItem(
        element: el,
        kind: ReceiptDocKind.products,
        products: _products(),
      );
    }

    if (t.isFinancial ||
        (t.isInvoiceField && t != ReceiptElementType.invoiceTitle)) {
      final pair = modern ? data.splitFor(t) : data.classicPairFor(t);
      if (pair == null) return null;
      final ltr =
          t.isFinancial ||
          t == ReceiptElementType.invoiceNumber ||
          t == ReceiptElementType.invoiceDateTime ||
          t == ReceiptElementType.customerPhone;
      // Classic info fields without a label print as plain text (unchanged);
      // money always keeps its own LTR value so the currency stays after it.
      if (modern || pair.label.trim().isNotEmpty || t.isFinancial) {
        return ReceiptDocItem(
          element: el,
          kind: ReceiptDocKind.keyValue,
          label: pair.label,
          value: pair.value,
          ltrValue: ltr,
          money: t.isFinancial,
        );
      }
      return _text(el, pair.value);
    }

    String? value;
    if (t.isCompanyConfig) {
      value = data.company.textFor(t);
    } else if (t == ReceiptElementType.thankYou && modern) {
      value = el.customText.trim().isNotEmpty ? el.customText : data.thankYou;
    } else if (t.hasCustomText) {
      value = el.customText;
    } else {
      value = data.textFor(t); // invoiceTitle
    }
    return _text(el, value);
  }

  ReceiptDocItem? _text(ReceiptElement el, String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return ReceiptDocItem(element: el, kind: ReceiptDocKind.text, value: value);
  }

  ReceiptDocProducts _products() {
    final inline = ReceiptDocument.currencyInlineFor(widthDots);
    final l = data.labels;
    final cur = data.currency.trim();
    String header(String localized, String fallback) =>
        localized.trim().isEmpty ? fallback : localized;
    String withCur(String h) => (inline || cur.isEmpty) ? h : '$h ($cur)';
    return ReceiptDocProducts(
      colItem: header(l.colItem, isAr ? 'الصنف' : 'Item'),
      colQty: header(l.colQty, isAr ? 'كمية' : 'Qty'),
      colPrice: withCur(header(l.colPrice, isAr ? 'سعر' : 'Price')),
      colTotal: withCur(header(l.colTotal, isAr ? 'إجمالي' : 'Total')),
      currencyInline: inline,
      lines: [
        for (final it in data.items)
          ReceiptDocLine(
            name: it.name,
            qty: _qty(it.quantity),
            price: data.amount(it.price),
            total: inline || modern ? data.money(it.total) : data.amount(it.total),
            detail: _detail(it),
          ),
      ],
    );
  }

  String _qty(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2);

  String _detail(ReceiptLineItem it) {
    final base = '${_qty(it.quantity)} × ${data.amount(it.price)}';
    return it.unit.trim().isEmpty ? base : '$base  •  ${it.unit.trim()}';
  }
}
