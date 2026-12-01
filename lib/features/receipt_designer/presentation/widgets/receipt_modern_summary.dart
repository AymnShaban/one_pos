part of 'template_receipt_view.dart';

extension _ModernSummary on _ModernPainter {
  Widget _summaryRow(ReceiptElement el, String label, String value) {
    final t = el.type;
    if (t == ReceiptElementType.total && el.bold) {
      return _grandTotal(el, label, value);
    }
    final strong = el.bold || t == ReceiptElementType.remaining;
    final size = el.fontSize;
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style: _style(
              size,
              weight: strong ? FontWeight.w700 : FontWeight.w400,
              color: strong ? _ModernPainter.ink : _ModernPainter.labelGrey,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _amount(
          value,
          _style(
            size,
            weight: strong ? FontWeight.w700 : FontWeight.w600,
            height: 1.5,
          ),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(3)),
      child: row,
    );
  }

  Widget _grandTotal(ReceiptElement el, String label, String value) {
    final labelSize = (el.fontSize * 0.72).clamp(12, 40).toDouble();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(8)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: v(6)),
        decoration: BoxDecoration(
          color: _ModernPainter.ink,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: _style(
                  labelSize,
                  weight: FontWeight.w700,
                  color: _ModernPainter.paper,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _amount(
              value,
              _style(
                el.fontSize,
                weight: FontWeight.w800,
                color: _ModernPainter.paper,
                height: 1.35,
              ),
              flex: 3,
            ),
          ],
        ),
      ),
    );
  }
}
