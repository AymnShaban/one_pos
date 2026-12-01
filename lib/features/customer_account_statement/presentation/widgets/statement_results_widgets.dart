import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../../../core/widgets/kpi_grid.dart';
import 'statement_formatters.dart';

export 'statement_formatters.dart';

class StatementSummaryHeader extends StatelessWidget {
  const StatementSummaryHeader({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.count,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 9.h),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14.sp,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    '${StatementFormatters.date(fromDate)} - ${StatementFormatters.date(toDate)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              "$count ${'transactions'.tr()}",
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

class StatementKpiGrid extends StatelessWidget {
  const StatementKpiGrid({super.key, required this.totals});

  final StatementTotals totals;

  @override
  Widget build(BuildContext context) {
    return KpiGrid(
      items: [
        KpiItem(
          label: 'opening_balance'.tr(),
          value: StatementFormatters.currency(totals.openingBalance),
          valueColor: statementSignColor(totals.openingBalance),
        ),
        KpiItem(
          label: 'total_debit'.tr(),
          value: StatementFormatters.currency(totals.totalDebit),
          valueColor: AppColors.red,
        ),
        KpiItem(
          label: 'total_credit'.tr(),
          value: StatementFormatters.currency(totals.totalCredit),
          valueColor: AppColors.green,
        ),
        KpiItem(
          label: 'closing_balance'.tr(),
          value: StatementFormatters.currency(totals.closingBalance),
          valueColor: statementSignColor(totals.closingBalance),
        ),
      ],
    );
  }
}

class StatementBalanceCard extends StatelessWidget {
  const StatementBalanceCard({
    super.key,
    required this.label,
    required this.amount,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String label;
  final double amount;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: backgroundColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance, size: 18.sp, color: accentColor),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          Text(
            StatementFormatters.currency(amount),
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: statementSignColor(amount),
            ),
          ),
        ],
      ),
    );
  }
}
