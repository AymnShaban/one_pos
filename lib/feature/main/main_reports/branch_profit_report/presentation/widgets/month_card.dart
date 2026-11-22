import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helper/helper.dart';
import '../../data/models/branch_profit_response_model.dart';
import 'branch_profit_bar_chart.dart';
import 'branch_profit_expandable_card.dart';
import 'branch_profit_formatters.dart';
import 'branch_profit_mini_chip.dart';
import 'branch_profit_stat_pill.dart';
import 'mini_charts.dart';

class BranchCard extends StatelessWidget {
  final RowModel data;
  final int index;

  const BranchCard({
    super.key,
    required this.data,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final d = data;
    final isNeg = d.netProfit < 0;
    final netColor = isNeg ? AppColors.red : AppColors.navyLight;
    final branchName = d.branchName ??
        d.branchEName ??
        'branch_profit.unknown_branch'.tr();

    return BranchProfitExpandableCard(
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      border: Border.all(color: AppColors.lineColor),
      leading: _IndexBadge(index: index),
      title: branchName,
      titleStyle: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.ink,
      ),
      subtitle: d.periodLabel,
      amount: BranchProfitFormatters.currency(d.netProfit),
      amountColor: netColor,
      stats: [
        BranchProfitStatPill(
          label: 'branch_profit.sales'.tr(),
          value: BranchProfitFormatters.compact(d.totalSales),
          bg: AppColors.tintBlue,
        ),
        BranchProfitStatPill(
          label: 'branch_profit.cost'.tr(),
          value: BranchProfitFormatters.compact(d.cost),
          bg: AppColors.tintGreen,
        ),
        BranchProfitStatPill(
          label: 'branch_profit.expense'.tr(),
          value: BranchProfitFormatters.compact(d.expended),
          bg: const Color(0xFFF7F9FC),
        ),
      ],
      detailBuilder: (_) => _BranchDetail(
        data: d,
        isNeg: isNeg,
        netColor: netColor,
      ),
    );
  }
}

class _IndexBadge extends StatelessWidget {
  final int index;

  const _IndexBadge({required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 12.w),
      child: Container(
        width: 38.w,
        height: 38.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.tintBlue,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          '${index + 1}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.navyLight,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

class _BranchDetail extends StatelessWidget {
  final RowModel data;
  final bool isNeg;
  final Color netColor;

  const _BranchDetail({
    required this.data,
    required this.isNeg,
    required this.netColor,
  });

  double _ratio(double value) =>
      data.totalSales > 0 ? (value / data.totalSales) * 100 : 0.0;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final titleStyle = TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.bold,
      color: AppColors.navyMid,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.lineColor)),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Row(
            children: [
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(d.benifit)),
                label: 'branch_profit.gross_margin'.tr(),
              ),
              SizedBox(width: 8.w),
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(d.expended)),
                label: 'branch_profit.expense_ratio'.tr(),
              ),
              SizedBox(width: 8.w),
              BranchProfitMiniChip(
                value: BranchProfitFormatters.percent(_ratio(d.netProfit)),
                label: 'branch_profit.net_margin'.tr(),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text('branch_profit.sales_distribution'.tr(), style: titleStyle),
          SizedBox(height: 8.h),
          DonutChartMini(
            values: [d.cost, d.expended, d.netProfit.abs()],
            colors: [AppColors.navyLight, AppColors.gold, netColor],
            labels: [
              'branch_profit.cost_of_sales'.tr(),
              'branch_profit.expense'.tr(),
              isNeg
                  ? 'branch_profit.loss'.tr()
                  : 'branch_profit.net_profit'.tr(),
            ],
          ),
          SizedBox(height: 18.h),
          Text('branch_profit.financial_comparison'.tr(), style: titleStyle),
          SizedBox(height: 8.h),
          BranchProfitBarChart(
            values: [d.totalSales, d.cost, d.benifit, d.expended, d.netProfit],
            colors: [
              AppColors.navyLight,
              AppColors.gold,
              AppColors.green,
              const Color(0xFFE57373),
              netColor,
            ],
            labels: [
              'branch_profit.sales'.tr(),
              'branch_profit.cost'.tr(),
              'branch_profit.gross_profit'.tr(),
              'branch_profit.expense'.tr(),
              'branch_profit.net_profit'.tr(),
            ],
          ),
        ],
      ),
    );
  }
}
