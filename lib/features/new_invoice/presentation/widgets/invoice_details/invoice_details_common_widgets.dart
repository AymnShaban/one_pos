part of '../../../new_invoice_imports.dart';

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: AppColors.mainAppColor),
        SizedBox(width: 8.w),
        Text(
          title,
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
        ),
        const Spacer(),
        if (trailing != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.mainAppColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              trailing!,
              style: AppTextTheme.labelSmall.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: AppTextTheme.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _LabeledValue({
    required this.label,
    required this.value,
    required this.alignEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextTheme.labelSmall.copyWith(color: AppColors.grey),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.black),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _TotalRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = highlight
        ? AppTextTheme.body1Bold.copyWith(color: AppColors.mainAppColor)
        : AppTextTheme.caption.copyWith(color: AppColors.black);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(value, style: style),
        Text(label, style: style),
      ],
    );
  }
}

String _money(double v, {String? symbol}) =>
    symbol != null ? '${v.toStringAsFixed(3)} $symbol' : v.toStringAsFixed(3);

String _num(num v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toString();
}

String _invoiceTypeLabel(int? typeId) {
  switch (typeId) {
    case 2:
      return 'invoice_details.type_sales'.tr();
    default:
      return 'invoice_details.type_invoice'.tr();
  }
}

String _payWayLabel(InvoiceDetailsPayWay p, bool isAr) {
  final name = isAr ? p.payWayName : p.payWayEnName;
  if (name?.trim().isNotEmpty == true) return name!;
  switch (p.payingType) {
    case 0:
      return 'invoice_details.cash'.tr();
    default:
      return 'invoice_details.deferred'.tr();
  }
}

extension _InvoiceSymbol on InvoiceDetailsModel {
  String get symbol => currencySymbol?.trim().isNotEmpty == true
      ? currencySymbol!
      : 'invoice_details.currency_default'.tr();
}
