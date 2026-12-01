part of 'template_receipt_view.dart';

class _ModernPainter extends _Painter {
  _ModernPainter(super.doc, super.isAr);

  static const Color ink = Color(0xFF111111);
  static const Color labelGrey = Color(0xFF5C5C5C);
  static const Color mutedGrey = Color(0xFF7A7A7A);
  static const Color dividerGrey = Color(0xFFC4C4C4);
  static const Color paper = Colors.white;

  static const String fontFamily = 'Cairo';

  static const int labelFlex = 42;
  static const int valueFlex = 58;

  static const double sideRatio = 0.076;

  double get side => doc.widthDots * sideRatio;

  bool get wideTable => doc.widthDots >= 1000;

  @override
  EdgeInsets get pagePadding => EdgeInsets.fromLTRB(side, v(32), side, v(20));

  @override
  double get columnGap => 12;

  @override
  Widget item(ReceiptDocItem it) {
    final el = it.element;
    switch (it.kind) {
      case ReceiptDocKind.logo:
        return logo(it, 10);
      case ReceiptDocKind.divider:
        return Padding(
          padding: EdgeInsets.symmetric(vertical: v(12)),
          child: Container(height: 1, color: dividerGrey),
        );
      case ReceiptDocKind.spacer:
        return SizedBox(height: it.spacerHeight);
      case ReceiptDocKind.products:
        return _table(el, it.products!);
      case ReceiptDocKind.keyValue:
        return el.type.isFinancial
            ? _summaryRow(el, it.label, it.value)
            : _infoRow(el, it.label, it.value);
      case ReceiptDocKind.text:
        return _text(el, it.value);
    }
  }

  Widget _text(ReceiptElement el, String value) {
    final t = el.type;
    final align = textAlign(el.align);
    if (t == ReceiptElementType.invoiceTitle) return _title(el, value);
    if (t == ReceiptElementType.companyName) {
      return Padding(
        padding: EdgeInsets.only(bottom: v(4)),
        child: Text(
          value,
          textAlign: align,
          style: _style(el.fontSize, weight: FontWeight.w700, height: 1.35),
        ),
      );
    }
    if (t.isCompanyConfig) {
      final ltr =
          t == ReceiptElementType.companyPhone ||
          t == ReceiptElementType.companyEmail;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: v(1)),
        child: Text(
          value,
          textAlign: align,
          textDirection: ltr ? TextDirection.ltr : null,
          style: _style(
            el.fontSize,
            weight: el.bold ? FontWeight.w600 : FontWeight.w400,
            color: el.bold ? ink : labelGrey,
            height: 1.45,
          ),
        ),
      );
    }
    if (t == ReceiptElementType.thankYou) {
      return Padding(
        padding: EdgeInsets.only(top: v(16), bottom: v(2)),
        child: Text(
          value,
          textAlign: align,
          style: _style(el.fontSize, weight: FontWeight.w600, height: 1.5),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(3)),
      child: Text(
        value,
        textAlign: align,
        style: _style(
          el.fontSize,
          weight: el.bold ? FontWeight.w700 : FontWeight.w400,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _title(ReceiptElement el, String value) {
    final alignment = switch (el.align) {
      ReceiptAlign.left => Alignment.centerLeft,
      ReceiptAlign.right => Alignment.centerRight,
      ReceiptAlign.center => Alignment.center,
    };
    return Padding(
      padding: EdgeInsets.only(top: v(12), bottom: v(2)),
      child: Align(
        alignment: alignment,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: v(4)),
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: _style(el.fontSize, weight: FontWeight.w700, height: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(ReceiptElement el, String label, String value) {
    final size = el.fontSize;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(3)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: labelFlex,
            child: Text(
              label,
              style: _style(size - 1, color: labelGrey, height: 1.55),
            ),
          ),
          Expanded(
            flex: valueFlex,
            child: Text(
              value,
              textAlign: TextAlign.start,
              style: _style(
                size,
                weight: el.bold ? FontWeight.w700 : FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _amount(String text, TextStyle style, {int flex = 1}) => Flexible(
    flex: flex,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        textDirection: TextDirection.ltr,
        style: style,
      ),
    ),
  );

  Widget _cell(String text, TextStyle style, {TextAlign? align}) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: align == TextAlign.center
        ? Alignment.center
        : AlignmentDirectional.centerEnd,
    child: Text(
      text,
      maxLines: 1,
      softWrap: false,
      textDirection: TextDirection.ltr,
      style: style,
    ),
  );

  @override
  Widget footer() {
    return Padding(
      padding: EdgeInsets.only(top: v(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 1, color: dividerGrey),
          SizedBox(height: v(6)),
          ...List.generate(
            doc.footer.length,
            (i) => Text(
              doc.footer[i],
              textAlign: TextAlign.center,
              style: _style(
                i == doc.footer.length - 1 ? 12 : 11,
                weight: i == doc.footer.length - 1
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: labelGrey,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _style(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double height = 1.5,
  }) => TextStyle(
    fontFamily: fontFamily,
    color: color,
    fontSize: size,
    height: lh(height),
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
  );
}
