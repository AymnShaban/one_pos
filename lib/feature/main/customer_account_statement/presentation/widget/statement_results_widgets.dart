import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';
import '../../../../../core/widgets/kpi_grid.dart';
import '../../data/models/customer_account_response_model.dart';

class StatementFormatters {
  const StatementFormatters._();

  static final NumberFormat _currency = NumberFormat('#,##0.000', 'en_US');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final List<DateFormat> _parsers = [
    'dd / MM / yyyy',
    'dd/MM/yyyy',
    'yyyy-MM-dd',
    'MM/dd/yyyy',
    'yyyy-MM-ddTHH:mm:ss',
    'yyyy-MM-ddTHH:mm:ss.SSS',
  ].map(DateFormat.new).toList(growable: false);

  static String currency(double amount) => _currency.format(amount);

  static String date(DateTime date) => _date.format(date);

  static double amount(String? value) => double.tryParse(value ?? '0') ?? 0.0;

  static DateTime? parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    final trimmed = value.trim();
    for (final parser in _parsers) {
      try {
        return parser.parse(trimmed);
      } catch (_) {}
    }
    return null;
  }
}

class StatementTotals {
  const StatementTotals({
    required this.count,
    required this.totalDebit,
    required this.totalCredit,
    required this.openingBalance,
    required this.closingBalance,
  });

  factory StatementTotals.fromItems(List<CustomerAccountStatementItemModel> items) {
    var debit = 0.0;
    var credit = 0.0;
    for (final item in items) {
      debit += StatementFormatters.amount(item.debit);
      credit += StatementFormatters.amount(item.credit);
    }
    return StatementTotals(
      count: items.length,
      totalDebit: debit,
      totalCredit: credit,
      openingBalance: items.isEmpty ? 0.0 : StatementFormatters.amount(items.first.balance),
      closingBalance: items.isEmpty ? 0.0 : StatementFormatters.amount(items.last.balance),
    );
  }

  final int count;
  final double totalDebit;
  final double totalCredit;
  final double openingBalance;
  final double closingBalance;

  double get netMovement => totalCredit - totalDebit;
}

Color _signColor(double value) => value >= 0 ? AppColors.green : AppColors.red;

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
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14.sp, color: AppColors.textMuted),
              SizedBox(width: 6.w),
              Text(
                '${StatementFormatters.date(fromDate)} - ${StatementFormatters.date(toDate)}',
                style: TextStyle(fontSize: 13.sp, color: AppColors.textDark, fontWeight: FontWeight.w500),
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
              "$count ${'transactions'.tr()}",
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.brandDark),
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
    return KpiGrid(items: [
      KpiItem(
        label: 'opening_balance'.tr(),
        value: StatementFormatters.currency(totals.openingBalance),
        valueColor: _signColor(totals.openingBalance),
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
        valueColor: _signColor(totals.closingBalance),
      ),
    ]);
  }
}

class StatementSectionHeader extends StatelessWidget {
  const StatementSectionHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'transactions'.tr(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: AppColors.brandDark),
        ),
        Text(
          "$count ${'transactions'.tr()}",
          style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted, fontWeight: FontWeight.w600),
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
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
            ],
          ),
          Text(
            StatementFormatters.currency(amount),
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: _signColor(amount)),
          ),
        ],
      ),
    );
  }
}

class StatementNetMovementBar extends StatelessWidget {
  const StatementNetMovementBar({super.key, required this.netBalance});

  static const Color _positiveColor = Color(0xFF8FE3C7);

  final double netBalance;

  @override
  Widget build(BuildContext context) {
    final isPositive = netBalance >= 0;
    final color = isPositive ? _positiveColor : Colors.redAccent;
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
        decoration: const BoxDecoration(color: AppColors.textDark),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(isPositive ? Icons.trending_up : Icons.trending_down, color: color, size: 18.sp),
                SizedBox(width: 8.w),
                Text('net_movement'.tr(), style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
              ],
            ),
            Text(
              StatementFormatters.currency(netBalance),
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 17.sp),
            ),
          ],
        ),
      ),
    );
  }
}
