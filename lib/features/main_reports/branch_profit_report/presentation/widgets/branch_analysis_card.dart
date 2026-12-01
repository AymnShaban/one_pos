import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';
import '../../data/models/branch_profit_response_model.dart';
import 'branch_profit_expandable_card.dart';
import 'branch_profit_formatters.dart';
import 'branch_profit_mini_chip.dart';
import 'branch_profit_stat_pill.dart';
import 'mini_charts.dart';

class BranchAnalysisCard extends StatelessWidget {
  final AnalysisRow row;
  final bool isLast;

  const BranchAnalysisCard({
    super.key,
    required this.row,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final balance = row.credit - row.debit;
    final isNeg = balance < 0;
    final netColor = isNeg ? AppColors.red : AppColors.green;
    final isHeader = row.isHeader;
    final emptyBg = AppColors.lineColor.withValues(alpha: 0.3);

    return BranchProfitExpandableCard(
      margin: EdgeInsets.fromLTRB(14.w, isLast ? 10.h : 0, 14.w, 5),
      title: row.label ?? '',
      titleStyle: TextStyle(
        fontSize: isHeader ? 15.sp : 14.sp,
        fontWeight: isHeader ? FontWeight.bold : FontWeight.w600,
        color: AppColors.ink,
      ),
      subtitle: isHeader
          ? 'branch_profit.analysis_header'.tr()
          : row.periodLabel,
      amount: BranchProfitFormatters.currency(balance),
      amountColor: netColor,
      stats: [
        BranchProfitStatPill(
          label: 'branch_profit.debit'.tr(),
          value: row.debit > 0
              ? BranchProfitFormatters.compact(row.debit)
              : '-',
          valueColor: row.debit > 0 ? AppColors.red : AppColors.muted,
          bg: row.debit > 0 ? AppColors.redBg : emptyBg,
        ),
        BranchProfitStatPill(
          label: 'branch_profit.credit'.tr(),
          value: row.credit > 0
              ? BranchProfitFormatters.compact(row.credit)
              : '-',
          valueColor: row.credit > 0 ? AppColors.green : AppColors.muted,
          bg: row.credit > 0 ? AppColors.greenBg : emptyBg,
        ),
        BranchProfitStatPill(
          label: 'branch_profit.balance'.tr(),
          value: BranchProfitFormatters.compact(balance),
          valueColor: balance >= 0 ? AppColors.green : AppColors.red,
          bg: balance >= 0 ? AppColors.greenBg : AppColors.redBg,
        ),
      ],
      detailBuilder: (_) => _AnalysisDetail(
        row: row,
        balance: balance,
        isNeg: isNeg,
        netColor: netColor,
      ),
    );
  }
}

class _AnalysisDetail extends StatelessWidget {
  final AnalysisRow row;
  final double balance;
  final bool isNeg;
  final Color netColor;

  const _AnalysisDetail({
    required this.row,
    required this.balance,
    required this.isNeg,
    required this.netColor,
  });

  double _ratio(double value) =>
      row.credit > 0 ? (value / row.credit) * 100 : 0.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 4.h, 10.w, 8.h),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Row(
            children: [
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(row.debit)),
                label: 'branch_profit.debit_ratio'.tr(),
                valueColor: AppColors.red,
                bg: AppColors.lightGray,
              ),
              SizedBox(width: 8.w),
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(balance.abs())),
                label: 'branch_profit.balance_ratio'.tr(),
                valueColor: AppColors.gold,
                bg: AppColors.lightGray,
              ),
              SizedBox(width: 8.w),
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(balance)),
                label: 'branch_profit.net_margin'.tr(),
                valueColor: netColor,
                bg: AppColors.lightGray,
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'branch_profit.distribution'.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.navyMid,
            ),
          ),
          SizedBox(height: 8.h),
          DonutChartMini(
            values: [row.debit.abs(), row.credit.abs(), balance.abs()],
            colors: [AppColors.red, AppColors.green, netColor],
            labels: [
              'branch_profit.debit'.tr(),
              'branch_profit.credit'.tr(),
              isNeg
                  ? 'branch_profit.net_loss'.tr()
                  : 'branch_profit.net_balance'.tr(),
            ],
          ),
        ],
      ),
    );
  }
}
