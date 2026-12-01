import 'dart:io';

import 'receipt_render_data.dart';
import 'receipt_template.dart';
import 'receipt_branding.dart';
import 'receipt_doc_parts.dart';

export 'receipt_doc_parts.dart';

class ReceiptDocument {
  final ReceiptStyle style;
  final int widthDots;
  final ReceiptPaperWidth paperWidth;

  final int elementSpacing;

  final List<ReceiptDocRow> rows;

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
      useDefaultLogo: template.useDefaultLogo,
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
  _Builder(
    this.style,
    this.data,
    this.widthDots,
    this.isAr,
    this.fileExists, {
    required this.useDefaultLogo,
  });

  final bool useDefaultLogo;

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
      if (path.isEmpty) {
        if (!useDefaultLogo) return null;
        return ReceiptDocItem(
          element: el,
          kind: ReceiptDocKind.logo,
          logoAsset: ReceiptTemplate.defaultLogoAsset,
        );
      }
      if (!fileExists(path)) return null;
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
      value = data.textFor(t);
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
      discountLabel: _discountLabel(),
      lines: [
        for (final it in data.items)
          ReceiptDocLine(
            name: it.name,
            qty: _qty(it.quantity),
            price: data.amount(it.price),
            total: inline || modern
                ? data.money(it.total)
                : data.amount(it.total),
            detail: _detail(it),
            unit: it.unit.trim(),
            discount: it.discount.abs() < 0.0005
                ? ''
                : data.amount(it.discount),
          ),
      ],
    );
  }

  String _discountLabel() {
    final d = data.designLabels.discount.trim();
    if (d.isNotEmpty) return d;
    final c = data.labels.discount.trim();
    if (c.isNotEmpty) return c;
    return isAr ? 'خصم' : 'Discount';
  }

  String _qty(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2);

  String _detail(ReceiptLineItem it) {
    final base = '${_qty(it.quantity)} × ${data.amount(it.price)}';
    return it.unit.trim().isEmpty ? base : '$base  •  ${it.unit.trim()}';
  }
}
