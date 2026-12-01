part of '../../new_invoice_imports.dart';

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filledColor,
    this.singleLineLabel = false,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? filledColor;
  final bool singleLineLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.r),
    );
    final filled = filledColor != null;
    final text = Text(
      label,
      maxLines: singleLineLabel ? 1 : null,
      overflow: singleLineLabel ? TextOverflow.ellipsis : null,
      style: AppTextTheme.body2Bold.copyWith(
        color: filled ? Colors.white : AppColors.mainAppColor,
      ),
    );
    return SizedBox(
      height: 48.h,
      child: filled
          ? ElevatedButton.icon(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: filledColor,
                shape: shape,
              ),
              icon: icon,
              label: text,
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.mainAppColor,
                side: const BorderSide(color: AppColors.mainAppColor),
                shape: shape,
              ),
              icon: icon,
              label: text,
            ),
    );
  }
}

class _SheetGrabber extends StatelessWidget {
  const _SheetGrabber();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColors.grey.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
    );
  }
}

class _PaperInfoBanner extends StatelessWidget {
  const _PaperInfoBanner({required this.paper});

  final ReceiptPaperWidth paper;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('print_sheet_paper'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.mainAppColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.straighten_rounded,
            size: 18.sp,
            color: AppColors.mainAppColor,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'printing.paper_from_designer'.tr(
                namedArgs: {'paper': receiptPaperLabel(paper)},
              ),
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareSaveRow extends StatelessWidget {
  const _ShareSaveRow({required this.invoice, required this.busy});

  final InvoiceDetailsModel invoice;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Builder(
            builder: (buttonContext) => _SheetButton(
              key: const ValueKey('print_sheet_share'),
              icon: const Icon(Icons.share_outlined),
              label: 'printing.share_pdf'.tr(),
              singleLineLabel: true,
              onPressed: busy
                  ? null
                  : () => InvoicePdfActions.share(
                      context,
                      invoice,
                      origin: InvoicePdfActions.originOf(buttonContext),
                    ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _SheetButton(
            key: const ValueKey('print_sheet_save'),
            icon: const Icon(Icons.download_outlined),
            label: 'printing.save_pdf'.tr(),
            singleLineLabel: true,
            onPressed: busy
                ? null
                : () => InvoicePdfActions.save(context, invoice),
          ),
        ),
      ],
    );
  }
}

class _PrinterPickerHeader extends StatelessWidget {
  const _PrinterPickerHeader({required this.onRefresh});

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'printing.select_printer'.tr(),
          style: AppTextTheme.caption.copyWith(color: AppColors.grey),
        ),
        const Spacer(),
        IconButton(
          onPressed: onRefresh,
          icon: Icon(Icons.refresh, size: 20.sp, color: AppColors.mainAppColor),
        ),
      ],
    );
  }
}
