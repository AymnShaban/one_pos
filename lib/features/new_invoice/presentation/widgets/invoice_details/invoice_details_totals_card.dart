part of '../../../new_invoice_imports.dart';

class _TotalsCard extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _TotalsCard({required this.invoice});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          _TotalRow(
            label: 'invoice_details.total'.tr(),
            value: guardedPrice(_money(invoice.totalValue)),
          ),
          SizedBox(height: 6.h),
          _TotalRow(
            label: 'invoice_details.total_discount'.tr(),
            value: guardedPrice(_money(invoice.totalDiscount)),
          ),
          SizedBox(height: 6.h),
          _TotalRow(
            label: 'invoice_details.total_addition'.tr(),
            value: guardedPrice(_money(invoice.totalAddition)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(
              height: 1,
              color: AppColors.grey.withValues(alpha: 0.3),
            ),
          ),
          _TotalRow(
            label: 'invoice_details.final_value'.tr(),
            value: guardedPrice(
              _money(invoice.finalValue, symbol: invoice.symbol),
            ),
            highlight: true,
          ),
        ],
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _FooterBar({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final branch = invoice.companyBranchName?.trim().isNotEmpty == true
        ? invoice.companyBranchName!
        : '${'invoice_details.branch'.tr()} ${invoice.companyBranchId ?? '-'}';
    final parts = [
      if (invoice.createdBy?.trim().isNotEmpty == true)
        '${'invoice_details.created_by'.tr()} ${invoice.createdBy}',
      branch,
      invoice.taxBill
          ? 'invoice_details.taxable'.tr()
          : 'invoice_details.non_taxable'.tr(),
    ];
    return Text(
      parts.join('  •  '),
      textAlign: TextAlign.center,
      style: AppTextTheme.labelSmall.copyWith(color: AppColors.grey),
    );
  }
}
