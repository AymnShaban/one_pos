part of 'template_receipt_view.dart';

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
        ...p.lines.map(
          (line) => Padding(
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
          ...List.generate(
            doc.footer.length,
            (i) => Text(
              doc.footer[i],
              textAlign: TextAlign.center,
              style: _style(
                i == doc.footer.length - 1 ? 11 : 10,
                i == doc.footer.length - 1,
              ),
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
