import 'package:easy_localization/easy_localization.dart';

import '../../item_movement_balance_import.dart';

class BalanceBottomBar extends StatelessWidget {
  const BalanceBottomBar({
    super.key,
    required this.closingBalance,
    required this.netMovement,
  });

  final double closingBalance;
  final double netMovement;

  static const Color _positiveColor = Color(0xFF8FE3C7);

  @override
  Widget build(BuildContext context) {
    final closingColor =
        closingBalance >= 0 ? _positiveColor : Colors.redAccent;
    final netColor = netMovement >= 0 ? _positiveColor : Colors.redAccent;

    return SafeArea(
      top: true,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
        decoration: BoxDecoration(
          color: AppColors.textDark,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BottomBarRow(
              icon: Icons.account_balance,
              iconColor: AppColors.white,
              label: 'closing_balance'.tr(),
              value: ReportFormatters.twoDecimalsOrZero(closingBalance),
              valueColor: closingColor,
              valueWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            Container(
              height: 1.h,
              color: Colors.white.withValues(alpha: 0.1),
            ),
            SizedBox(height: 8.h),
            _BottomBarRow(
              icon: netMovement >= 0 ? Icons.trending_up : Icons.trending_down,
              iconColor: netColor,
              label: 'net_movement'.tr(),
              value: ReportFormatters.twoDecimalsOrZero(netMovement),
              valueColor: netColor,
              valueWeight: FontWeight.w800,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBarRow extends StatelessWidget {
  const _BottomBarRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.valueWeight,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;
  final FontWeight valueWeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 18.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: valueWeight,
            fontSize: 18.sp,
          ),
        ),
      ],
    );
  }
}
