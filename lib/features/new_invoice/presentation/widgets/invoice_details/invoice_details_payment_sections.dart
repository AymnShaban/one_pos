part of '../../../new_invoice_imports.dart';

class _PaymentsSection extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _PaymentsSection({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.payments_outlined,
          title: 'invoice_details.payment_methods'.tr(),
        ),
        SizedBox(height: 6.h),
        _Card(
          child: Column(
            children: invoice.payWays.map((p) {
              final name = _payWayLabel(p, isAr);
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Row(
                  children: [
                    Text(
                      _money(p.localValue, symbol: invoice.symbol),
                      style: AppTextTheme.body2Bold.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          name,
                          style: AppTextTheme.body2Bold.copyWith(
                            color: AppColors.black,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${'invoice_details.rate'.tr()} ${_num(p.rate)}',
                          style: AppTextTheme.labelSmall.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 10.w),
                    Icon(
                      Icons.credit_card,
                      size: 20.sp,
                      color: AppColors.mainAppColor,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DiscountsSection extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _DiscountsSection({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.discount_outlined,
          title: 'invoice_details.discounts_additions'.tr(),
        ),
        SizedBox(height: 6.h),
        _Card(
          child: Column(
            children: invoice.discounts.map((d) {
              final name = isAr
                  ? (d.accountArName ?? d.accountEnName ?? '-')
                  : (d.accountEnName ?? d.accountArName ?? '-');
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${'invoice_details.discount'.tr()}: ${_money(d.discount)}   '
                          '${'invoice_details.add'.tr()}: ${_money(d.addation)}',
                          style: AppTextTheme.labelSmall.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        Text(
                          name,
                          style: AppTextTheme.body2Bold.copyWith(
                            color: AppColors.black,
                          ),
                        ),
                      ],
                    ),
                    if (d.notes?.trim().isNotEmpty == true)
                      Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: Text(
                          d.notes!,
                          textAlign: TextAlign.end,
                          style: AppTextTheme.labelSmall.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
