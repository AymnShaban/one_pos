import 'package:easy_localization/easy_localization.dart';

import '../../items_movement_import.dart';
import 'item_movement_info_chips.dart';
import 'item_movement_transaction_tile.dart';
import 'item_movement_transactions_sheet.dart';

class ItemMovementItemDetails extends StatelessWidget {
  const ItemMovementItemDetails({super.key, required this.item});

  static const int previewCount = 5;

  final ItemMovementItemModel item;

  @override
  Widget build(BuildContext context) {
    final rows = item.rows;
    final previewLength = rows.length < previewCount
        ? rows.length
        : previewCount;

    return Container(
      width: double.infinity,
      color: AppColors.backgroundColor,
      padding: EdgeInsets.all(12.w),
      child: Column(
        children: [
          ItemMovementStatsPanel(item: item),
          SizedBox(height: 12.h),
          if (rows.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'movement_details'.tr(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  '${rows.length} ${'transactions'.tr()}',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            ...rows
                .take(previewLength)
                .map((row) => ItemMovementTransactionTile(row: row)),
            if (rows.length > previewCount)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Center(
                  child: TextButton(
                    onPressed: () =>
                        ItemMovementTransactionsSheet.show(context, item),
                    child: Text(
                      '+ ${rows.length - previewCount} ${'more_transactions'.tr()}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class ItemMovementStatsPanel extends StatelessWidget {
  const ItemMovementStatsPanel({super.key, required this.item});

  final ItemMovementItemModel item;

  @override
  Widget build(BuildContext context) {
    final balance = item.finalBalance ?? 0;
    const fmt = ReportFormatters.threeDecimals;

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.line.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ItemMovementStatItem(
                icon: Icons.arrow_downward,
                label: 'total_in'.tr(),
                value: fmt(item.totalInQty ?? 0),
                color: AppColors.green,
              ),
              ItemMovementStatItem(
                icon: Icons.arrow_upward,
                label: 'total_out'.tr(),
                value: fmt(item.totalOutQty ?? 0),
                color: AppColors.red,
              ),
              ItemMovementStatItem(
                icon: Icons.account_balance,
                label: 'balance'.tr(),
                value: fmt(balance),
                color: balance >= 0 ? AppColors.green : AppColors.red,
                isBold: true,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              ItemMovementStatItem(
                icon: Icons.trending_up,
                label: 'max_purchase'.tr(),
                value: fmt(item.maxPurchase),
                color: AppColors.orange,
              ),
              ItemMovementStatItem(
                icon: Icons.trending_down,
                label: 'min_purchase'.tr(),
                value: fmt(item.minPurchase),
                color: AppColors.orange,
              ),
              ItemMovementStatItem(
                icon: Icons.equalizer,
                label: 'avg_purchase'.tr(),
                value: fmt(item.avgPurchase),
                color: AppColors.orange,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              ItemMovementStatItem(
                icon: Icons.sell,
                label: 'max_sell'.tr(),
                value: fmt(item.maxSell),
                color: AppColors.purple,
              ),
              ItemMovementStatItem(
                icon: Icons.sell,
                label: 'min_sell'.tr(),
                value: fmt(item.minSell),
                color: AppColors.purple,
              ),
              ItemMovementStatItem(
                icon: Icons.sell,
                label: 'avg_sell'.tr(),
                value: fmt(item.avgSell),
                color: AppColors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
