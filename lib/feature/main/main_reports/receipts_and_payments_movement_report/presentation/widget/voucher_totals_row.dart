import 'package:easy_localization/easy_localization.dart';

import '../../receipts_and_payments_movement_report_import.dart';

class VoucherTotalsRow extends StatelessWidget {
  final double totalReceipts;
  final double totalPayments;

  const VoucherTotalsRow({
    super.key,
    required this.totalReceipts,
    required this.totalPayments,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: VoucherTotalTile(
            label: "total_receipt".tr(),
            value: totalReceipts,
            colors: const [AppColors.teal, Color(0xFF0E8A70)],
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: VoucherTotalTile(
            label: "total_payment".tr(),
            value: totalPayments,
            colors: const [AppColors.red, Color(0xFFA32D28)],
          ),
        ),
      ],
    );
  }
}

class VoucherTotalTile extends StatelessWidget {
  final String label;
  final double value;
  final List<Color> colors;

  const VoucherTotalTile({
    super.key,
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 10.5.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            formatNumber(value, decimals: 3),
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 15.sp,
            ),
          ),
        ],
      ),
    );
  }
}
