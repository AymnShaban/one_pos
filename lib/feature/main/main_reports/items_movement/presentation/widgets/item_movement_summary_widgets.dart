import 'package:easy_localization/easy_localization.dart';

import '../../items_movement_import.dart';

class ItemMovementTotals {
  const ItemMovementTotals({required this.totalIn, required this.totalOut});

  factory ItemMovementTotals.fromItems(List<ItemMovementItemModel> items) {
    var totalIn = 0.0;
    var totalOut = 0.0;
    for (final item in items) {
      totalIn += item.totalInQty ?? 0;
      totalOut += item.totalOutQty ?? 0;
    }
    return ItemMovementTotals(totalIn: totalIn, totalOut: totalOut);
  }

  final double totalIn;
  final double totalOut;

  double get net => totalIn - totalOut;
}

class ItemMovementSummaryHeader extends StatelessWidget {
  const ItemMovementSummaryHeader({
    super.key,
    required this.dateRange,
    required this.itemsCount,
  });

  final String dateRange;
  final int itemsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 14.sp,
                color: AppColors.textMuted,
              ),
              SizedBox(width: 6.w),
              Text(
                dateRange,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              '$itemsCount ${'items'.tr()}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.brandDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ItemMovementKpis extends StatelessWidget {
  const ItemMovementKpis({
    super.key,
    required this.itemsCount,
    required this.totals,
  });

  final int itemsCount;
  final ItemMovementTotals totals;

  @override
  Widget build(BuildContext context) {
    final net = totals.net;
    return KpiGrid(
      items: [
        KpiItem(
          label: 'total_items'.tr(),
          value: itemsCount.toString(),
          valueColor: AppColors.blue,
        ),
        KpiItem(
          label: 'total_in'.tr(),
          value: ReportFormatters.threeDecimals(totals.totalIn),
          valueColor: AppColors.green,
        ),
        KpiItem(
          label: 'total_out'.tr(),
          value: ReportFormatters.threeDecimals(totals.totalOut),
          valueColor: AppColors.red,
        ),
        KpiItem(
          label: 'net_balance'.tr(),
          value: ReportFormatters.threeDecimals(net),
          valueColor: net >= 0 ? AppColors.green : AppColors.red,
        ),
      ],
    );
  }
}

class ItemMovementSectionHeader extends StatelessWidget {
  const ItemMovementSectionHeader({super.key, required this.itemsCount});

  final int itemsCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'items_details'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: AppColors.brandDark,
          ),
        ),
        Text(
          '$itemsCount ${'items'.tr()}',
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ItemMovementNetBalanceCard extends StatelessWidget {
  const ItemMovementNetBalanceCard({super.key, required this.netBalance});

  final double netBalance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.blueBg.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance, size: 18.sp, color: AppColors.blue),
              SizedBox(width: 8.w),
              Text(
                'net_balance'.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          Text(
            ReportFormatters.threeDecimals(netBalance),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: netBalance >= 0 ? AppColors.green : AppColors.red,
            ),
          ),
        ],
      ),
    );
  }
}

class ItemMovementNetMovementBar extends StatelessWidget {
  const ItemMovementNetMovementBar({super.key, required this.netBalance});

  final double netBalance;

  static const Color _positiveColor = Color(0xFF8FE3C7);

  @override
  Widget build(BuildContext context) {
    final isPositive = netBalance >= 0;
    final color = isPositive ? _positiveColor : Colors.redAccent;
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        decoration: const BoxDecoration(color: AppColors.textDark),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: color,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'net_movement'.tr(),
                  style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                ),
              ],
            ),
            Text(
              ReportFormatters.threeDecimals(netBalance),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 17.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
