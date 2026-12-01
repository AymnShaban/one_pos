part of '../../../new_invoice_imports.dart';

class _HeaderCard extends StatelessWidget {
  static final DateFormat _dateFormat = DateFormat(
    'yyyy/MM/dd — HH:mm',
    'en_US',
  );

  final InvoiceDetailsModel invoice;

  const _HeaderCard({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final date = invoice.invoiceDate != null
        ? _dateFormat.format(invoice.invoiceDate!)
        : '';
    return _Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Badge(
                label: _invoiceTypeLabel(invoice.invoiceTypeId),
                color: AppColors.tealAccentColor,
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14.sp,
                    color: AppColors.grey,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    date,
                    style: AppTextTheme.labelSmall.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'invoice_details.invoice_number'.tr(),
                style: AppTextTheme.caption.copyWith(color: AppColors.grey),
              ),
              SizedBox(height: 4.h),
              Text(
                '#${invoice.invoiceNo}',
                style: AppTextTheme.titleLargeBold.copyWith(
                  color: AppColors.mainAppColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _CustomerCard({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final storeName = invoice.items.isNotEmpty
        ? invoice.items.first.storeName
        : null;
    return _Card(
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: AppColors.mainAppColor.withValues(alpha: 0.1),
            child: Icon(
              Icons.person_outline,
              color: AppColors.mainAppColor,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _LabeledValue(
              label: 'invoice_details.customer'.tr(),
              value: invoice.customerName?.trim().isNotEmpty == true
                  ? invoice.customerName!
                  : '-',
              alignEnd: false,
            ),
          ),
          if (storeName?.trim().isNotEmpty == true)
            _LabeledValue(
              label: 'invoice_details.store'.tr(),
              value: storeName!,
              alignEnd: true,
            ),
        ],
      ),
    );
  }
}
