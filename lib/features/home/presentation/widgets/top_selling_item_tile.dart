part of '../../home_imports.dart';

class TopSellingItemTile extends StatelessWidget {
  final TopSellingItemModel item;
  final int rank;
  final double maxQty;

  const TopSellingItemTile({
    super.key,
    required this.item,
    required this.rank,
    required this.maxQty,
  });

  static final NumberFormat _revenueFormat = NumberFormat('#,##0.000', 'en_US');

  static const List<(Color, Color)> _podium = [
    (Color(0xFFFFF4C2), Color(0xFF9A6A00)),
    (Color(0xFFEEF0F4), Color(0xFF64748B)),
    (Color(0xFFFFEDD5), Color(0xFFC2410C)),
  ];
  static const (Color, Color) _rest = (
    Color(0xFFEEF2FF),
    AppColors.mainAppColor,
  );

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
    final (badgeBg, badgeFg) = rank < _podium.length ? _podium[rank] : _rest;
    final ratio = maxQty <= 0 ? 0.0 : (item.totalQty / maxQty).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              '${rank + 1}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: badgeFg,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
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
                SizedBox(height: 8.h),
                _TopSellingProgressBar(ratio: ratio),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          _TopSellingFigures(
            qty: item.totalQty.toStringAsFixed(0),
            revenue: _revenueFormat.format(item.totalRevenue),
          ),
        ],
      ),
    );
  }
}

class _TopSellingProgressBar extends StatelessWidget {
  final double ratio;

  const _TopSellingProgressBar({required this.ratio});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(4.r);
    return Container(
      height: 5.h,
      decoration: BoxDecoration(
        color: const Color(0xFFEDF1FC),
        borderRadius: radius,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: ratio,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF5A78EE),
            borderRadius: radius,
          ),
        ),
      ),
    );
  }
}

class _TopSellingFigures extends StatelessWidget {
  final String qty;
  final String revenue;

  const _TopSellingFigures({required this.qty, required this.revenue});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              qty,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            SizedBox(width: 4.w),
            Text(
              'units'.tr(),
              style: TextStyle(fontSize: 10.sp, color: AppColors.textMuted),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          revenue,
          style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
