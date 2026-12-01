part of '../../../basket_imports.dart';

extension _BalanceSummaryExt on _BasketPosSummaryState {
  Widget _buildBalanceSummary(double paid, double remaining) {
    return Row(
      children: [
        Expanded(
          child: _columnInfo(
            'new_invoice.paid'.tr(),
            guardedPrice(paid.toStringAsFixed(3)),
            color: Colors.green,
          ),
        ),
        SizedBox(width: 8.cw),
        Expanded(
          child: _columnInfo(
            'new_invoice.unpaid'.tr(),
            guardedPrice(remaining.toStringAsFixed(3)),
            color: Colors.red,
          ),
        ),
      ],
    );
  }
}
