part of '../../../basket_imports.dart';

extension _TotalsSectionExt on _BasketPosSummaryState {
  Widget _buildTotalsSection(double total, double net, double discountAmount) {
    if (!appCanSeePrices) {
      return const PriceGuard(child: SizedBox());
    }
    return Row(
      children: [
        Expanded(
          child: _summaryBox(
            'common.total'.tr().toUpperCase(),
            total.toStringAsFixed(3),
            AppColors.tealAccentColor,
          ),
        ),
        SizedBox(width: 8.cw),
        Expanded(
          child: _summaryBox(
            'new_invoice.net'.tr().toUpperCase(),
            net.toStringAsFixed(3),
            AppColors.mainAppColor,
          ),
        ),

        SizedBox(width: 4.cw),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Row(
                children: [
                  Flexible(child: _radioOption('new_invoice.add'.tr(), true)),
                  Flexible(
                    child: _radioOption('new_invoice.discount'.tr(), false),
                  ),
                ],
              ),
              Row(
                children: [
                  Text('%', style: AppTextTheme.captionBold),
                  SizedBox(width: 4.cw),
                  Expanded(
                    child: _smallInput((val) {
                      final parsed = NumericInput.parse(val) ?? 0;
                      updateState(() {
                        _discountPercent = _isDiscountAddition
                            ? FinancialRules.nonNegative(parsed)
                            : FinancialRules.clampDiscountPercent(parsed);
                      });
                    }, _discountPercent.toStringAsFixed(0)),
                  ),
                  Text('=', style: AppTextTheme.captionBold),
                  SizedBox(width: 4.cw),
                  Expanded(
                    child: _smallValueBox(discountAmount.toStringAsFixed(3), (
                      val,
                    ) {
                      final amount = NumericInput.parse(val) ?? 0;
                      final pct = total > 0 ? (amount / total) * 100 : 0;
                      updateState(() {
                        _discountPercent = _isDiscountAddition
                            ? FinancialRules.nonNegative(pct)
                            : FinancialRules.clampDiscountPercent(pct);
                      });
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryBox(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.ch),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8.cr),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextTheme.captionBold.copyWith(color: Colors.white),
          ),
          Text(
            value,
            style: AppTextTheme.captionBold.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _radioOption(String label, bool value) {
    final enabled = value || BasketPricingPolicy.current().canApplyDiscounts;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<bool>(
          value: value,
          groupValue: _isDiscountAddition,
          onChanged: enabled
              ? (val) => updateState(() => _isDiscountAddition = val!)
              : null,
          activeColor: AppColors.mainAppColor,
          visualDensity: VisualDensity.compact,
        ),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.sp),
          ),
        ),
      ],
    );
  }

  Widget _smallInput(Function(String) onChanged, String initial) {
    return Container(
      height: 30.ch,
      padding: EdgeInsets.only(bottom: 10.ch),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.cr),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        style: AppTextTheme.captionBold,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: const InputDecoration(border: InputBorder.none),
        onChanged: onChanged,
      ),
    );
  }

  Widget _smallValueBox(String value, Function(String) onChanged) {
    return EditableSmallBox(value: value, onChanged: onChanged, decimals: 3);
  }
}
