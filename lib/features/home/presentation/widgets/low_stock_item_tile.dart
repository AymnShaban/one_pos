part of '../../home_imports.dart';

class LowStockItemTile extends StatelessWidget {
  final LowStockItemModel item;

  const LowStockItemTile({super.key, required this.item});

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
    final isNegative = item.totalQty < 0;
    final Color dotColor = isNegative ? AppColors.red : AppColors.amber;
    final Color badgeBg = isNegative ? AppColors.redBg : AppColors.amberBg;
    final Color qtyColor = isNegative
        ? AppColors.errorText
        : HomeSectionPalette.amberText;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Container(
            width: 7.w,
            height: 7.w,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              _displayName(context.isArabic),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
                height: 1.35,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            constraints: BoxConstraints(minWidth: 54.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              item.totalQty.toStringAsFixed(0),
              textDirection: ui.TextDirection.ltr,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: qtyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LowStockLegend extends StatelessWidget {
  const LowStockLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [
        HomeSectionChip(
          label: 'home.low_stock_negative_legend'.tr(),
          background: AppColors.redBg,
          foreground: AppColors.errorText,
          fontWeight: FontWeight.w700,
        ),
        HomeSectionChip(
          label: 'home.low_stock_minimum_legend'.tr(),
          background: AppColors.amberBg,
          foreground: HomeSectionPalette.amberText,
          fontWeight: FontWeight.w700,
        ),
      ],
    );
  }
}
