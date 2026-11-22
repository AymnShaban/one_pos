part of '../../home_imports.dart';

class TopSellingItemTile extends StatelessWidget {
  final TopSellingItemModel item;
  final int rank;

  const TopSellingItemTile({
    super.key,
    required this.item,
    required this.rank,
  });

  static final NumberFormat _revenueFormat =
      NumberFormat('#,##0.000', 'en_US');

  static const List<Color> _podiumColors = [
    Color(0xFFFFD700),
    Color(0xFFC0C0C0),
    Color(0xFFCD7F32),
  ];

  String _displayName(bool isRTL) {
    if (isRTL) {
      return item.arName?.isNotEmpty == true
          ? item.arName!
          : item.enName ?? 'item_name'.tr();
    }
    return item.enName?.isNotEmpty == true
        ? item.enName!
        : item.arName ?? 'item_name'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final isTopThree = rank < _podiumColors.length;
    final isRTL = context.locale.languageCode == 'ar';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: HomeCardDecoration.card(),
      child: Row(
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: isTopThree
                  ? _podiumColors[rank]
                  : AppColors.line.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Center(
              child: Text(
                '${rank + 1}',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: isTopThree ? Colors.white : AppColors.textMuted,
                ),
              ),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _revenueFormat.format(item.totalRevenue),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blue,
                ),
              ),
              Text(
                '${item.totalQty.toStringAsFixed(0)} ${'units'.tr()}',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
