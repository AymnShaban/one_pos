import 'package:easy_localization/easy_localization.dart';

import '../../items_movement_import.dart';
import 'item_movement_info_chips.dart';

class ItemMovementTransactionTile extends StatelessWidget {
  const ItemMovementTransactionTile({
    super.key,
    required this.row,
    this.detailed = false,
  });

  final ItemMovementRowModel row;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final inQty = row.qty1 ?? 0;
    final outQty = row.qty2 ?? 0;
    final balance = inQty - outQty;

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(detailed ? 12.w : 10.w),
      decoration: BoxDecoration(
        color: detailed ? AppColors.backgroundColor : AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.line.withValues(alpha: detailed ? 0.5 : 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  row.billName,
                  style: TextStyle(
                    fontSize: detailed ? 14.sp : 13.sp,
                    fontWeight: detailed ? FontWeight.bold : FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  maxLines: detailed ? null : 1,
                  overflow: detailed ? null : TextOverflow.ellipsis,
                ),
              ),
              if (row.isPosted)
                _PostedBadge(verticalPadding: detailed ? 1.h : 2.h),
            ],
          ),
          SizedBox(height: detailed ? 6.h : 4.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children: [
              ItemMovementInfoChip(
                icon: Icons.calendar_today,
                value: ReportFormatters.dateString(row.date),
              ),
              ItemMovementInfoChip(icon: Icons.storefront, value: row.store),
              if (row.customer.isNotEmpty)
                ItemMovementInfoChip(icon: Icons.person, value: row.customer),
              if (detailed && row.costCenter.isNotEmpty)
                ItemMovementInfoChip(
                  icon: Icons.account_balance,
                  value: row.costCenter,
                ),
            ],
          ),
          SizedBox(height: detailed ? 8.h : 6.h),
          Row(
            children: [
              ItemMovementQtyChip(
                label: 'in'.tr(),
                value: inQty,
                color: AppColors.green,
              ),
              ItemMovementQtyChip(
                label: 'out'.tr(),
                value: outQty,
                color: AppColors.red,
              ),
              ItemMovementQtyChip(
                label: 'balance'.tr(),
                value: balance,
                color: balance >= 0 ? AppColors.blue : AppColors.red,
              ),
            ],
          ),
          if (row.itemSerials.isNotEmpty)
            ItemMovementExtraInfo(
              icon: Icons.qr_code,
              label: 'serials'.tr(),
              value: row.itemSerials,
            ),
          if (detailed && row.expireDate.isNotEmpty)
            ItemMovementExtraInfo(
              icon: Icons.calendar_month,
              label: 'expire_date'.tr(),
              value: row.expireDate,
            ),
          if (row.explanationItem.isNotEmpty)
            ItemMovementExtraInfo(
              icon: Icons.description,
              label: 'explanation'.tr(),
              value: row.explanationItem,
            ),
          if (row.notes.isNotEmpty)
            ItemMovementExtraInfo(
              icon: Icons.note,
              label: 'notes'.tr(),
              value: row.notes,
            ),
        ],
      ),
    );
  }
}

class _PostedBadge extends StatelessWidget {
  const _PostedBadge({required this.verticalPadding});

  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: verticalPadding),
      decoration: BoxDecoration(
        color: AppColors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        'posted'.tr(),
        style: TextStyle(
          fontSize: 9.sp,
          color: AppColors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
