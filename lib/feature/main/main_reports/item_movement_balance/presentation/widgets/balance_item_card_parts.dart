import 'package:easy_localization/easy_localization.dart';

import '../../item_movement_balance_import.dart';

class BalanceItemHeader extends StatelessWidget {
  const BalanceItemHeader({super.key, required this.item});

  final ItemMovementBalanceItemModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColors.blueBg,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(Icons.inventory_2, size: 18.sp, color: AppColors.blue),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.mtName,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.barcode.isNotEmpty)
                Text(
                  '${'barcode'.tr()}: ${item.barcode}',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: AppColors.blue.withValues(alpha: 0.2)),
          ),
          child: Text(
            'item'.tr(),
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColors.blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class BalanceSectionTitle extends StatelessWidget {
  const BalanceSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }
}

class BalanceValueRow extends StatelessWidget {
  const BalanceValueRow({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
  });

  final IconData? icon;
  final String label;
  final String value;
  final Color color;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final rowIcon = icon;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          if (rowIcon != null) ...[
            Icon(rowIcon, size: 14.sp, color: color),
            SizedBox(width: 8.w),
          ] else
            SizedBox(width: 24.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 14.sp : 13.sp,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class BalanceDottedDivider extends StatelessWidget {
  const BalanceDottedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final strong = AppColors.blue.withValues(alpha: 0.3);
    final soft = AppColors.blue.withValues(alpha: 0.1);
    return Row(
      children: [
        Expanded(child: _GradientLine(colors: [strong, soft])),
        SizedBox(width: 8.w),
        Icon(Icons.circle, size: 6.sp, color: strong),
        SizedBox(width: 8.w),
        Expanded(child: _GradientLine(colors: [soft, strong])),
      ],
    );
  }
}

class _GradientLine extends StatelessWidget {
  const _GradientLine({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.5.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }
}
