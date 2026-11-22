import 'package:easy_localization/easy_localization.dart';

import '../../item_movement_balance_import.dart';
import 'balance_item_card_parts.dart';

class BalanceItemCard extends StatelessWidget {
  const BalanceItemCard({super.key, required this.item, required this.index});

  final ItemMovementBalanceItemModel item;
  final int index;

  @override
  Widget build(BuildContext context) {
    const fmt = ReportFormatters.twoDecimalsOrZero;
    final isEven = index % 2 == 0;
    final opening = 'opening'.tr();
    final incoming = 'incoming'.tr();
    final outgoing = 'outgoing'.tr();
    final balance = 'balance'.tr();

    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isEven ? AppColors.white : AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.04),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BalanceItemHeader(item: item),
          SizedBox(height: 16.h),
          BalanceSectionTitle('quantities'.tr()),
          SizedBox(height: 6.h),
          BalanceValueRow(
            icon: Icons.trending_up,
            label: opening,
            value: fmt(item.bRasid),
            color: AppColors.blue,
          ),
          BalanceValueRow(
            icon: Icons.arrow_downward,
            label: incoming,
            value: fmt(item.matEnt),
            color: AppColors.green,
          ),
          BalanceValueRow(
            icon: Icons.arrow_upward,
            label: outgoing,
            value: fmt(item.matOut),
            color: AppColors.red,
          ),
          BalanceValueRow(
            icon: Icons.account_balance,
            label: balance,
            value: fmt(item.afRasid),
            color: item.afRasid >= 0 ? AppColors.green : AppColors.red,
            isBold: true,
          ),
          SizedBox(height: 12.h),
          const BalanceDottedDivider(),
          SizedBox(height: 12.h),
          BalanceSectionTitle('costs'.tr()),
          SizedBox(height: 6.h),
          BalanceValueRow(
            label: opening,
            value: fmt(item.bCost),
            color: AppColors.blue,
          ),
          BalanceValueRow(
            label: incoming,
            value: fmt(item.entCost),
            color: AppColors.green,
          ),
          BalanceValueRow(
            label: outgoing,
            value: fmt(item.outCost),
            color: AppColors.red,
          ),
          BalanceValueRow(
            label: balance,
            value: fmt(item.matCost),
            color: item.matCost >= 0 ? AppColors.green : AppColors.red,
            isBold: true,
          ),
          SizedBox(height: 12.h),
          const BalanceDottedDivider(),
          SizedBox(height: 12.h),
          BalanceSectionTitle('totals'.tr()),
          SizedBox(height: 6.h),
          BalanceValueRow(
            label: opening,
            value: fmt(item.bTotal),
            color: AppColors.blue,
          ),
          BalanceValueRow(
            label: incoming,
            value: fmt(item.entTotal),
            color: AppColors.green,
          ),
          BalanceValueRow(
            label: outgoing,
            value: fmt(item.outTotal),
            color: AppColors.red,
          ),
          BalanceValueRow(
            label: balance,
            value: fmt(item.matTotal),
            color: item.matTotal >= 0 ? AppColors.green : AppColors.red,
            isBold: true,
          ),
        ],
      ),
    );
  }
}
