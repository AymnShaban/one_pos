import 'package:easy_localization/easy_localization.dart';

import '../../item_movement_balance_import.dart';

class ItemMovementBalanceTotals {
  const ItemMovementBalanceTotals({
    required this.itemsCount,
    required this.opening,
    required this.incoming,
    required this.outgoing,
    required this.closing,
  });

  factory ItemMovementBalanceTotals.fromRows(
    List<ItemMovementBalanceItemModel> rows,
  ) {
    var count = 0;
    var opening = 0.0;
    var incoming = 0.0;
    var outgoing = 0.0;
    var closing = 0.0;
    for (final row in rows) {
      if (row.isGroupHeader) continue;
      count++;
      opening += row.bRasid;
      incoming += row.matEnt;
      outgoing += row.matOut;
      closing += row.afRasid;
    }
    return ItemMovementBalanceTotals(
      itemsCount: count,
      opening: opening,
      incoming: incoming,
      outgoing: outgoing,
      closing: closing,
    );
  }

  final int itemsCount;
  final double opening;
  final double incoming;
  final double outgoing;
  final double closing;

  double get netMovement => incoming - outgoing;
}

class BalanceSummaryHeader extends StatelessWidget {
  const BalanceSummaryHeader({
    super.key,
    required this.dateRange,
    required this.itemsCount,
  });

  final String dateRange;
  final int itemsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16.sp,
                color: AppColors.textMuted,
              ),
              SizedBox(width: 8.w),
              Text(
                dateRange,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.blueBg,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              '$itemsCount ${'items'.tr()}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BalanceKpis extends StatelessWidget {
  const BalanceKpis({super.key, required this.totals});

  final ItemMovementBalanceTotals totals;

  @override
  Widget build(BuildContext context) {
    const fmt = ReportFormatters.twoDecimalsOrZero;
    return KpiGrid(
      items: [
        KpiItem(
          label: 'opening_balance'.tr(),
          value: fmt(totals.opening),
          valueColor: AppColors.blue,
        ),
        KpiItem(
          label: 'incoming'.tr(),
          value: fmt(totals.incoming),
          valueColor: AppColors.green,
        ),
        KpiItem(
          label: 'outgoing'.tr(),
          value: fmt(totals.outgoing),
          valueColor: AppColors.red,
        ),
        KpiItem(
          label: 'closing_balance'.tr(),
          value: fmt(totals.closing),
          valueColor: totals.closing >= 0 ? AppColors.green : AppColors.red,
        ),
      ],
    );
  }
}

class BalanceSectionHeader extends StatelessWidget {
  const BalanceSectionHeader({super.key, required this.itemsCount});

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
            fontSize: 16.sp,
            color: AppColors.textDark,
          ),
        ),
        Text(
          '$itemsCount ${'items'.tr()}',
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class BalanceGroupHeaderCard extends StatelessWidget {
  const BalanceGroupHeaderCard({super.key, required this.item});

  final ItemMovementBalanceItemModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.blue.withValues(alpha: 0.15),
            AppColors.blue.withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(Icons.folder, size: 18.sp, color: AppColors.white),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              item.groupName ?? 'group'.tr(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.blue,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              'group'.tr(),
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
