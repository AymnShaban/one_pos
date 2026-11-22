part of '../../../new_invoice_imports.dart';

class _TotalsSection extends StatelessWidget {
  final CartState cartState;
  final bool isAdditionMode;
  final TextEditingController discountPercentController;
  final TextEditingController additionPercentController;
  final ValueChanged<bool> onToggleMode;
  final ValueChanged<double> onDiscountChanged;
  final ValueChanged<double> onAdditionChanged;

  const _TotalsSection({
    required this.cartState,
    required this.isAdditionMode,
    required this.discountPercentController,
    required this.additionPercentController,
    required this.onToggleMode,
    required this.onDiscountChanged,
    required this.onAdditionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PriceGuard(
                child: _AmountBadge(
                  value: cartState.subtotal.toStringAsFixed(2),
                  color: AppColors.secondaryColor,
                ),
              ),
              Text(
                'new_invoice.total'.tr(),
                style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          Row(
            children: [
              Row(
                children: [
                  _RadioToggle(
                    label:    'new_invoice.discount'.tr(),
                    selected: !isAdditionMode,
                    onTap:    () => onToggleMode(false),
                  ),
                  SizedBox(width: 12.w),
                  _RadioToggle(
                    label:    'new_invoice.add'.tr(),
                    selected: isAdditionMode,
                    onTap:    () => onToggleMode(true),
                  ),
                ],
              ),
              SizedBox(width: 10.w),

              Expanded(
                child: Row(
                  children: [
                    Text(
                      '%',
                      style: AppTextTheme.body2Bold
                          .copyWith(color: AppColors.black),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: TextField(
                        controller: isAdditionMode
                            ? additionPercentController
                            : discountPercentController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTextTheme.caption
                            .copyWith(color: AppColors.black),
                        onChanged: (v) {
                          final p = double.tryParse(v) ?? 0;
                          isAdditionMode
                              ? onAdditionChanged(p)
                              : onDiscountChanged(p);
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 8.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                                color: AppColors.mainAppColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                                color: AppColors.mainAppColor, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PriceGuard(
                child: _AmountBadge(
                  value: cartState.totalAfterAdjustments.toStringAsFixed(2),
                  color: AppColors.mainAppColor,
                ),
              ),
              Text(
                'new_invoice.net'.tr(),
                style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountBadge extends StatelessWidget {
  final String value;
  final Color color;

  const _AmountBadge({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        value,
        style: AppTextTheme.body2Bold.copyWith(color: AppColors.white),
      ),
    );
  }
}

class _RadioToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 18.w,
            height: 18.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.mainAppColor, width: 2),
              color: selected
                  ? AppColors.mainAppColor
                  : Colors.transparent,
            ),
            child: selected
                ? Icon(Icons.check,
                color: AppColors.white, size: 11.sp)
                : null,
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style:
            AppTextTheme.caption.copyWith(color: AppColors.black),
          ),
        ],
      ),
    );
  }
}
