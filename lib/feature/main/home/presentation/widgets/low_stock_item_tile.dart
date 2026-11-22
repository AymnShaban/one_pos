part of '../../home_imports.dart';

class LowStockItemTile extends StatelessWidget {
  final LowStockItemModel item;

  const LowStockItemTile({super.key, required this.item});

  static const Color _warningYellow = Color(0xFFFFD700);

  String _displayName(bool isRTL) {
    if (!isRTL) {
      return item.mteName?.isNotEmpty == true
          ? item.mteName!
          : item.mtName ?? 'item_name'.tr();
    }
    return item.mtName?.isNotEmpty == true
        ? item.mtName!
        : item.mteName ?? 'item_name'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final isCritical = item.totalQty < -100;
    final isWarning = item.totalQty < -10;
    final isRTL = context.locale.languageCode == 'ar';

    final Color barColor = isCritical
        ? AppColors.red
        : isWarning
            ? AppColors.orange
            : _warningYellow;
    final Color badgeColor = isCritical
        ? AppColors.red.withValues(alpha: 0.12)
        : isWarning
            ? AppColors.orange.withValues(alpha: 0.12)
            : _warningYellow.withValues(alpha: 0.15);
    final Color qtyColor = isCritical
        ? AppColors.red
        : isWarning
            ? AppColors.orange
            : const Color(0xFFD4A800);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: HomeCardDecoration.card(),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 20.h,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              _displayName(isRTL),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xff1A1A1A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              item.totalQty.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: qtyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
