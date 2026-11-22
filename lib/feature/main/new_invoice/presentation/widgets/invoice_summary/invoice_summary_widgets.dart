part of '../../../new_invoice_imports.dart';

class _InvoiceSummaryAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final int invoiceNumber;

  const _InvoiceSummaryAppBar({required this.invoiceNumber});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.mainAppColor,
      automaticallyImplyLeading: true,
      iconTheme: IconThemeData(color: AppColors.white),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${'new_invoice.invoice_number'.tr()} $invoiceNumber',
            style: AppTextTheme.caption.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            'new_invoice.total'.tr(),
            style: AppTextTheme.caption.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

class _SummaryFields extends StatelessWidget {
  final CartState cartState;

  const _SummaryFields({required this.cartState});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            items: [
              (
              label: 'new_invoice.paid'.tr(),
              value: cartState.totalPaid.toStringAsFixed(2),
              ),
              (
              label: 'new_invoice.unpaid'.tr(),
              value: cartState.remaining.toStringAsFixed(2),
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _SummaryCard(
            items: [
              (
              label: 'new_invoice.total_quantity'.tr(),
              value: '${cartState.totalQuantity}',
              ),
              (
              label: 'new_invoice.item_count'.tr(),
              value: '${cartState.activeItems.length}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<({String label, String value})> items;

  const _SummaryCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.mainAppColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: items
            .map(
              (item) => Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.value,
                  style: AppTextTheme.body2Bold
                      .copyWith(color: AppColors.black),
                ),
                Text(
                  item.label,
                  style: AppTextTheme.caption
                      .copyWith(color: AppColors.grey),
                ),
              ],
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  final Map<String, dynamic>? editInvoice;

  const _CustomerRow({this.editInvoice});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.mainAppColor.withValues(alpha: 0.1),
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r)),
          ),
          child: Text(
            'common.search'.tr(),
            style: AppTextTheme.caption
                .copyWith(color: AppColors.mainAppColor),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'new_invoice.to_account'.tr(),
                style:
                AppTextTheme.caption.copyWith(color: AppColors.grey),
              ),
              SizedBox(height: 4.h),
              Container(
                height: 40.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.secondaryColor),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    editInvoice != null
                        ? '${editInvoice!['CustomerName']}'
                        : 'new_invoice.search_account'.tr(),
                    style: AppTextTheme.caption
                        .copyWith(color: AppColors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isEdit;
  final bool hasReceipts;
  final VoidCallback onTap;

  const _SubmitButton({
    required this.isEdit,
    required this.hasReceipts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<NewInvoiceBloc, bool>(
      (bloc) => bloc.state.submitStatus == Status.loading,
    );

    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton.icon(
        onPressed: hasReceipts && !isLoading ? onTap : null,
        icon: isLoading
            ? SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            color: AppColors.white,
            strokeWidth: 2,
          ),
        )
            : Icon(
          isEdit ? Icons.edit_rounded : Icons.save_rounded,
          color: AppColors.white,
        ),
        label: Text(
          isEdit ? 'new_invoice.edit'.tr() : 'new_invoice.save'.tr(),
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: hasReceipts
              ? AppColors.mainAppColor
              : AppColors.mainAppColor.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r)),
          elevation: 0,
        ),
      ),
    );
  }
}
