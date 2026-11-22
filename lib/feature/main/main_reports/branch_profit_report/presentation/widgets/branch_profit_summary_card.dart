import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helper/helper.dart';
import 'branch_profit_formatters.dart';
import 'branch_profit_totals.dart';

class BranchProfitSummaryCard extends StatelessWidget {
  final BranchProfitTotals totals;

  const BranchProfitSummaryCard({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final analysisOnly = totals.isAnalysisOnly;
    return Container(
      margin: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 0),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.tintCream,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.tintCreamLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            analysisOnly
                ? 'branch_profit.total_balance'.tr()
                : 'branch_profit.total_net_profit'.tr(),
            style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
          ),
          SizedBox(height: 4.h),
          Text(
            BranchProfitFormatters.currency(totals.netProfit),
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: totals.netProfit < 0 ? AppColors.red : AppColors.navyMid,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _TotalBox(
                label: analysisOnly
                    ? 'branch_profit.total_credit'.tr()
                    : 'branch_profit.sales'.tr(),
                value: BranchProfitFormatters.whole(totals.sales),
              ),
              SizedBox(width: 8.w),
              _TotalBox(
                label: analysisOnly
                    ? 'branch_profit.total_debit'.tr()
                    : 'branch_profit.cost'.tr(),
                value: BranchProfitFormatters.whole(totals.cost),
              ),
              SizedBox(width: 8.w),
              _TotalBox(
                label: 'branch_profit.expenses'.tr(),
                value: BranchProfitFormatters.whole(totals.expended),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalBox extends StatelessWidget {
  final String label;
  final String value;

  const _TotalBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9.r),
          border: Border.all(color: AppColors.tintCreamLine),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(fontSize: 10.sp, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
