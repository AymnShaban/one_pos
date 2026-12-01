part of 'template_receipt_view.dart';

extension _ModernTable on _ModernPainter {
  static const int itemFlex = 44;
  static const int qtyFlex = 14;
  static const int priceFlex = 19;
  static const int totalFlex = 23;

  Widget _table(ReceiptElement el, ReceiptDocProducts p) {
    final columns = p.currencyInline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tableHeader(el, p, columns: columns),
        ...List.generate(
          p.lines.length,
          (i) => _tableLine(
            el,
            p,
            p.lines[i],
            columns: columns,
            last: i == p.lines.length - 1,
          ),
        ),
        Container(height: 1.5, color: _ModernPainter.ink),
      ],
    );
  }

  TextStyle _headStyle(ReceiptElement el) => _style(
    (el.fontSize - 3).clamp(10, 100).toDouble(),
    weight: FontWeight.w700,
    height: 1.5,
  );

  Widget _tableHeader(
    ReceiptElement el,
    ReceiptDocProducts p, {
    required bool columns,
  }) {
    final s = _headStyle(el);
    Widget head(String text, int flex, TextAlign align) => Expanded(
      flex: flex,
      child: Text(text, textAlign: align, style: s),
    );
    return Container(
      padding: EdgeInsets.symmetric(vertical: v(4)),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _ModernPainter.ink, width: 1.5),
          bottom: BorderSide(color: _ModernPainter.ink, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: columns
            ? [
                head(p.colItem, itemFlex, TextAlign.start),
                head(p.colQty, qtyFlex, TextAlign.center),
                head(p.colPrice, priceFlex, TextAlign.end),
                head(p.colTotal, totalFlex, TextAlign.end),
              ]
            : [head(p.colItem, 1, TextAlign.start)],
      ),
    );
  }

  Widget _tableLine(
    ReceiptElement el,
    ReceiptDocProducts p,
    ReceiptDocLine line, {
    required bool columns,
    required bool last,
  }) {
    final size = el.fontSize;
    final detail = (size - 3).clamp(9, 100).toDouble();
    final name = Text(
      line.name,
      textAlign: TextAlign.start,
      style: _style(size, weight: FontWeight.w600, height: 1.45),
    );
    final muted = _style(detail, color: _ModernPainter.mutedGrey, height: 1.45);
    final discount = line.discount.isEmpty
        ? null
        : Text(
            '${p.discountLabel}: -${line.discount}',
            textAlign: TextAlign.start,
            style: muted,
          );
    final body = columns
        ? _columnsLine(el, line, name, muted, discount)
        : _stackedLine(el, line, name, muted, discount);
    return Padding(
      padding: EdgeInsets.only(top: v(6), bottom: v(last ? 6 : 0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          body,
          if (!last) ...[
            SizedBox(height: v(6)),
            const ReceiptDashedLine(color: _ModernPainter.dividerGrey),
          ],
        ],
      ),
    );
  }

  Widget _columnsLine(
    ReceiptElement el,
    ReceiptDocLine line,
    Widget name,
    TextStyle muted,
    Widget? discount,
  ) {
    final figure = _style(
      el.fontSize - 1,
      weight: FontWeight.w500,
      height: 1.45,
    );
    final strong = _style(
      el.fontSize - 1,
      weight: FontWeight.w700,
      height: 1.45,
    );
    Widget cell(String t, int flex, TextStyle s, {TextAlign? align}) =>
        Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: _cell(t, s, align: align),
          ),
        );
    final unit = Text(line.unit, textAlign: TextAlign.start, style: muted);
    final figures = [
      cell(line.qty, qtyFlex, figure, align: TextAlign.center),
      cell(line.price, priceFlex, figure),
      cell(line.total, totalFlex, strong),
    ];
    if (wideTable) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: itemFlex,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [name, if (line.unit.isNotEmpty) unit, ?discount],
            ),
          ),
          ...figures,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        name,
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: itemFlex, child: unit),
            ...figures,
          ],
        ),
        ?discount,
      ],
    );
  }

  Widget _stackedLine(
    ReceiptElement el,
    ReceiptDocLine line,
    Widget name,
    TextStyle muted,
    Widget? discount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        name,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                line.detail,
                textAlign: TextAlign.start,
                style: muted,
              ),
            ),
            const SizedBox(width: 10),
            _amount(
              line.total,
              _style(el.fontSize - 1, weight: FontWeight.w700, height: 1.45),
            ),
          ],
        ),
        ?discount,
      ],
    );
  }
}
