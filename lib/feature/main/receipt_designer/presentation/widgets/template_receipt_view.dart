import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../data/models/receipt_render_data.dart';
import '../../data/models/receipt_template.dart';
import '../../domain/receipt_document.dart';

/// THE shared receipt renderer. The editor preview and the real print path
/// (which captures this exact widget to a raster image → ESC/POS / PDF) both
/// draw the same [ReceiptDocument], so what you preview is what prints.
///
/// The renderer makes no layout decisions of its own: which rows, columns and
/// elements appear, their texts, money strings, paper width and element
/// spacing all come from [ReceiptDocument.build]. Black-on-white, fixed pixel
/// widths (no ScreenUtil) for deterministic raster output. The mandatory
/// TheOne branding footer ([ReceiptDocument.footer]) is always drawn last.
///
/// [onElementTap] / [selectedElementId] are preview-only: the designer passes
/// them to make elements tappable and outline the selected one. The print path
/// never passes them, so the printed raster carries no selection styling.
class TemplateReceiptView extends StatelessWidget {
  final ReceiptTemplate template;
  final ReceiptRenderData data;
  final bool isAr;

  /// Printable width in dots; defaults to the template's paper width.
  final int? widthDots;

  /// A prebuilt document (the print path passes the one it logged/tested);
  /// when null it is built from [template] + [data] + [widthDots].
  final ReceiptDocument? document;

  /// Preview-only selection (null on the print path).
  final String? selectedElementId;
  final ValueChanged<String>? onElementTap;

  const TemplateReceiptView({
    super.key,
    required this.template,
    required this.data,
    this.isAr = true,
    this.widthDots,
    this.document,
    this.selectedElementId,
    this.onElementTap,
  });

  ReceiptDocument get resolvedDocument =>
      document ??
      ReceiptDocument.build(template, data, widthDots: widthDots, isAr: isAr);

  @override
  Widget build(BuildContext context) {
    final doc = resolvedDocument;
    final painter = doc.style == ReceiptStyle.modern
        ? _ModernPainter(doc, isAr)
        : _ClassicPainter(doc, isAr);
    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        width: doc.widthDots.toDouble(),
        color: Colors.white,
        padding: painter.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in doc.rows) _row(painter, row),
            painter.footer(),
          ],
        ),
      ),
    );
  }

  /// A single-column row spans the full width; a multi-column row lays its
  /// columns out with `Expanded(flex)` in saved order (the ambient
  /// Directionality mirrors them in Arabic, exactly like the preview), so
  /// long text wraps inside its own column without disturbing the others.
  Widget _row(_Painter p, ReceiptDocRow row) {
    List<Widget> column(ReceiptDocColumn c) => [
      for (final item in c.items)
        selectableReceiptElement(
          id: item.id,
          selectedId: selectedElementId,
          onTap: onElementTap,
          child: p.item(item),
        ),
    ];

    if (!row.isMultiColumn) {
      final children = column(row.columns.first);
      return children.length == 1
          ? children.first
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            );
    }
    final cols = <Widget>[];
    for (var i = 0; i < row.columns.length; i++) {
      if (i > 0) cols.add(SizedBox(width: p.columnGap));
      cols.add(
        Expanded(
          flex: row.columns[i].flex,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: column(row.columns[i]),
          ),
        ),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: cols);
  }
}

/// Style-specific drawing of document items. [v] scales a vertical gap and
/// [lh] a line height by the element-spacing factor; both are the identity
/// at the default (Normal) spacing, so existing receipts are pixel-identical.
abstract class _Painter {
  _Painter(this.doc, this.isAr) : s = doc.spacingFactor;

  final ReceiptDocument doc;
  final bool isAr;
  final double s;

  double v(double px) => s == 1 ? px : px * s;

  /// Scales only the extra leading above 1.0; never below 1.15 (or the
  /// original value if that is smaller) so glyphs are never clipped.
  double lh(double h) {
    if (s == 1) return h;
    final scaled = 1 + (h - 1) * s;
    final floor = h < 1.15 ? h : 1.15;
    return scaled < floor ? floor : scaled;
  }

  EdgeInsets get pagePadding;
  double get columnGap;
  Widget item(ReceiptDocItem item);
  Widget footer();

  TextAlign textAlign(ReceiptAlign a) {
    switch (a) {
      case ReceiptAlign.left:
        return TextAlign.left;
      case ReceiptAlign.right:
        return TextAlign.right;
      case ReceiptAlign.center:
        return TextAlign.center;
    }
  }

  Widget logo(ReceiptDocItem it, double bottom) => Padding(
    padding: EdgeInsets.only(bottom: v(bottom)),
    child: Center(
      child: Image.file(
        File(it.logoPath),
        height: it.element.logoHeight,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    ),
  );
}

/// [ReceiptStyle.classic] — black "label … value" lines + products table.
class _ClassicPainter extends _Painter {
  _ClassicPainter(super.doc, super.isAr);

  @override
  EdgeInsets get pagePadding =>
      EdgeInsets.symmetric(horizontal: 12, vertical: v(10));

  @override
  double get columnGap => 6;

  @override
  Widget item(ReceiptDocItem it) {
    final el = it.element;
    switch (it.kind) {
      case ReceiptDocKind.logo:
        return logo(it, 6);
      case ReceiptDocKind.divider:
        return Padding(
          padding: EdgeInsets.symmetric(vertical: v(6)),
          child: const ReceiptDashedLine(color: Colors.black),
        );
      case ReceiptDocKind.spacer:
        return SizedBox(height: it.spacerHeight);
      case ReceiptDocKind.products:
        return _productsTable(el, it.products!);
      case ReceiptDocKind.keyValue:
        return _keyValue(el, it.label, it.value, ltrValue: it.ltrValue);
      case ReceiptDocKind.text:
        return Padding(
          padding: EdgeInsets.symmetric(vertical: v(1.5)),
          child: Text(
            it.value,
            textAlign: textAlign(el.align),
            style: _style(el.fontSize, el.bold),
          ),
        );
    }
  }

  /// One "label … value" line. Numbers, dates and money are laid out LTR so
  /// signs, separators and currency never get reordered by RTL bidi.
  Widget _keyValue(
    ReceiptElement el,
    String label,
    String value, {
    required bool ltrValue,
  }) {
    final style = _style(el.fontSize, el.bold);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(1.5)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, textAlign: TextAlign.start, style: style),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textDirection: ltrValue ? TextDirection.ltr : null,
              textAlign: ltrValue
                  ? (isAr ? TextAlign.left : TextAlign.right)
                  : TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productsTable(ReceiptElement el, ReceiptDocProducts p) {
    final head = _style(el.fontSize, true);
    final body = _style(el.fontSize, false);
    // Fixed column proportions (name 8 / qty 3 / price 4 / total 4) so every
    // row lines up with the header; names wrap instead of being cut, numbers
    // stay on one line (LTR so the currency follows the amount).
    Widget cell(
      String s,
      int flex,
      TextAlign a,
      TextStyle st, {
      bool wrap = false,
      bool ltr = false,
    }) => Expanded(
      flex: flex,
      child: Text(
        s,
        textAlign: a,
        textDirection: ltr ? TextDirection.ltr : null,
        style: st,
        maxLines: wrap ? null : 1,
        overflow: wrap ? null : TextOverflow.ellipsis,
      ),
    );
    final numEnd = isAr ? TextAlign.left : TextAlign.right;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: v(2)),
          child: Row(
            children: [
              cell(p.colItem, 8, TextAlign.start, head, wrap: true),
              cell(p.colQty, 3, TextAlign.center, head, wrap: true),
              cell(p.colPrice, 4, TextAlign.center, head, wrap: true),
              cell(p.colTotal, 4, TextAlign.end, head, wrap: true),
            ],
          ),
        ),
        for (final line in p.lines)
          Padding(
            padding: EdgeInsets.symmetric(vertical: v(1)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cell(line.name, 8, TextAlign.start, body, wrap: true),
                cell(line.qty, 3, TextAlign.center, body, ltr: true),
                cell(line.price, 4, TextAlign.center, body, ltr: true),
                cell(line.total, 4, numEnd, body, ltr: true),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget footer() {
    return Padding(
      padding: EdgeInsets.only(top: v(6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ReceiptDashedLine(color: Colors.black),
          SizedBox(height: v(6)),
          for (var i = 0; i < doc.footer.length; i++)
            Text(
              doc.footer[i],
              textAlign: TextAlign.center,
              style: _style(
                i == doc.footer.length - 1 ? 11 : 10,
                i == doc.footer.length - 1,
              ),
            ),
        ],
      ),
    );
  }

  TextStyle _style(double size, bool bold) => TextStyle(
    color: Colors.black,
    fontSize: size,
    height: lh(1.25),
    fontWeight: bold ? FontWeight.bold : FontWeight.w400,
  );
}

/// [ReceiptStyle.modern] — the Default Invoice, reproducing the reference
/// design in `design/` (defaultInvoice.png + defaultInvoice.png_1.png).
///
/// Geometry was measured from the reference at 80mm (576 dots): ~7.6% side
/// margins, a 42 / 58 label / value split, light-grey dividers with ~14-dot
/// breathing room, muted labels with bold black values, and two-line product
/// entries (bold name; "qty × price • unit" with the bold line total at the
/// end). Side margins scale with the paper width so 58mm keeps the same
/// proportions; font sizes come from the template's elements.
class _ModernPainter extends _Painter {
  _ModernPainter(super.doc, super.isAr);

  // Palette sampled from the reference.
  static const Color ink = Color(0xFF111111);
  static const Color labelGrey = Color(0xFF6B6B6B);
  static const Color mutedGrey = Color(0xFF8C8C8C);
  static const Color dividerGrey = Color(0xFFC8C8C8);

  static const String fontFamily = 'Cairo';

  /// Label column share of the content width (value column gets the rest).
  static const int labelFlex = 42;
  static const int valueFlex = 58;

  @override
  EdgeInsets get pagePadding {
    final side = doc.widthDots * 0.076;
    return EdgeInsets.fromLTRB(side, v(40), side, v(24));
  }

  @override
  double get columnGap => 8;

  @override
  Widget item(ReceiptDocItem it) {
    final el = it.element;
    switch (it.kind) {
      case ReceiptDocKind.logo:
        return logo(it, 8);
      case ReceiptDocKind.divider:
        return Padding(
          padding: EdgeInsets.symmetric(vertical: v(14)),
          child: Container(height: 1, color: dividerGrey),
        );
      case ReceiptDocKind.spacer:
        return SizedBox(height: it.spacerHeight);
      case ReceiptDocKind.products:
        return _items(el, it.products!);
      case ReceiptDocKind.keyValue:
        return _splitRow(el, it.label, it.value, isMoney: it.money);
      case ReceiptDocKind.text:
        return _text(el, it.value);
    }
  }

  /// Free text: company config, invoice title, custom / thank-you text.
  Widget _text(ReceiptElement el, String value) {
    final t = el.type;
    Color color = ink;
    var padding = EdgeInsets.symmetric(vertical: v(2));
    double height = 1.6;
    if (t.isCompanyConfig) {
      if (t == ReceiptElementType.companyName) {
        padding = EdgeInsets.only(bottom: v(14));
        height = 1.5;
      } else if (!el.bold) {
        color = labelGrey;
      }
    } else if (t == ReceiptElementType.thankYou) {
      color = labelGrey;
      padding = EdgeInsets.only(top: v(22), bottom: v(4));
      height = 2.0;
    } else if (t == ReceiptElementType.customText) {
      // default padding / height
    } else {
      padding = EdgeInsets.symmetric(vertical: v(6)); // invoiceTitle
    }
    return Padding(
      padding: padding,
      child: Text(
        value,
        textAlign: textAlign(el.align),
        style: _style(el.fontSize, bold: el.bold, color: color, height: height),
      ),
    );
  }

  /// "label | value" row: muted label at the start, bold value in the value
  /// column. A bold element (the final total) renders its label bold black too.
  Widget _splitRow(
    ReceiptElement el,
    String label,
    String value, {
    required bool isMoney,
  }) {
    final emphasized = el.bold;
    final size = el.fontSize;
    final height = emphasized ? 1.6 : 2.35;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(emphasized ? 14 : 6)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: labelFlex,
            child: Text(
              label,
              style: _style(
                size,
                bold: emphasized,
                color: emphasized ? ink : labelGrey,
                height: height,
              ),
            ),
          ),
          Expanded(
            flex: valueFlex,
            child: isMoney
                ? _money(value, size, height: height, alignStart: true)
                : Text(
                    value,
                    textAlign: TextAlign.start,
                    style: _style(size, bold: true, height: height),
                  ),
          ),
        ],
      ),
    );
  }

  /// Money is laid out LTR ("288.30 ج.م") so the amount precedes the currency
  /// exactly as in the reference, in both Arabic and English receipts.
  Widget _money(
    String text,
    double size, {
    required double height,
    required bool alignStart,
  }) {
    final align = alignStart == isAr ? TextAlign.right : TextAlign.left;
    return Text(
      text,
      textDirection: TextDirection.ltr,
      textAlign: align,
      style: _style(size, bold: true, height: height),
    );
  }

  /// Product entries: bold name on its own line(s); below it the muted
  /// "qty × price • unit" at the start and the bold line total at the end.
  Widget _items(ReceiptElement el, ReceiptDocProducts p) {
    final nameSize = el.fontSize;
    final detailSize = (el.fontSize - 3).clamp(8, 100).toDouble();
    final totalSize = (el.fontSize - 1).clamp(8, 100).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < p.lines.length; i++)
          Padding(
            padding: EdgeInsets.only(
              top: v(6),
              bottom: v(i == p.lines.length - 1 ? 4 : 19),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  p.lines[i].name,
                  textAlign: TextAlign.start,
                  style: _style(nameSize, bold: true, height: 1.8),
                ),
                SizedBox(height: v(10)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        p.lines[i].detail,
                        textAlign: TextAlign.start,
                        style: _style(
                          detailSize,
                          color: mutedGrey,
                          height: 1.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _money(
                      p.lines[i].total,
                      totalSize,
                      height: 1.8,
                      alignStart: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The mandatory TheOne branding (same lines as classic), styled to sit
  /// quietly under the design's own thank-you line.
  @override
  Widget footer() {
    return Padding(
      padding: EdgeInsets.only(top: v(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 1, color: dividerGrey),
          SizedBox(height: v(6)),
          for (var i = 0; i < doc.footer.length; i++)
            Text(
              doc.footer[i],
              textAlign: TextAlign.center,
              style: _style(
                i == doc.footer.length - 1 ? 12 : 11,
                bold: i == doc.footer.length - 1,
                color: labelGrey,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }

  TextStyle _style(
    double size, {
    bool bold = false,
    Color color = ink,
    double height = 1.6,
  }) => TextStyle(
    fontFamily: fontFamily,
    color: color,
    fontSize: size,
    height: lh(height),
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
  );
}

/// Wraps a rendered element so the designer preview can select it. With no
/// [onTap] (the print path) the child is returned untouched. The highlight is a
/// foreground decoration, so it never changes the receipt's layout.
Widget selectableReceiptElement({
  required String id,
  required String? selectedId,
  required ValueChanged<String>? onTap,
  required Widget child,
}) {
  if (onTap == null) return child;
  final selected = id == selectedId;
  return GestureDetector(
    key: ValueKey('receipt_el_$id'),
    behavior: HitTestBehavior.opaque,
    onTap: () => onTap(id),
    child: Container(
      foregroundDecoration: selected
          ? BoxDecoration(
              color: AppColors.mainAppColor.withValues(alpha: 0.06),
              border: Border.all(color: AppColors.mainAppColor, width: 2),
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      child: child,
    ),
  );
}

/// A full-width dashed rule (receipt separator).
class ReceiptDashedLine extends StatelessWidget {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  const ReceiptDashedLine({
    super.key,
    required this.color,
    this.thickness = 1,
    this.dash = 4,
    this.gap = 3,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color, thickness, dash, gap)),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  _DashPainter(this.color, this.thickness, this.dash, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += dash + gap) {
      final w = (x + dash > size.width) ? size.width - x : dash;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, thickness), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color ||
      old.thickness != thickness ||
      old.dash != dash ||
      old.gap != gap;
}

