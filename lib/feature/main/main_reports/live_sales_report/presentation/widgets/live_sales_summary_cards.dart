part of '../../live_sales_report_imports.dart';

double? _parseNum(String s) {
  final cleaned = s.replaceAll(',', '').replaceAll('%', '').trim();
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

String _formatNum(double v, {int decimals = 3}) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(decimals).split('.');
  final intPart = parts[0];
  final buf = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    buf.write(intPart[i]);
    final remaining = intPart.length - 1 - i;
    if (remaining > 0 && remaining % 3 == 0) buf.write(',');
  }
  final decimalsPart = decimals > 0 ? '.${parts[1]}' : '';
  return '${neg ? '-' : ''}$buf$decimalsPart';
}

class _SalesTotals {
  final double value;
  final double cost;
  final double profit;
  final double qty;

  const _SalesTotals({
    required this.value,
    required this.cost,
    required this.profit,
    required this.qty,
  });

  factory _SalesTotals.fromPages(List<SalesMovementsReportPage> pages) {
    double sumOf(String Function(SalesMovementsReportPage) pick) =>
        pages.fold(0.0, (acc, p) => acc + (_parseNum(pick(p)) ?? 0));
    return _SalesTotals(
      value: sumOf((p) => p.sumFinalValue),
      cost: sumOf((p) => p.sumBliCost),
      profit: sumOf((p) => p.sumProfit),
      qty: sumOf((p) => p.sumQty),
    );
  }

  double get profitRatio => value == 0 ? 0.0 : profit / value * 100;

  double get profitOfCost => cost == 0 ? 0.0 : profit / cost * 100;
}

class _SummaryCards extends StatelessWidget {
  final _SalesTotals totals;

  const _SummaryCards({required this.totals});

  List<_SummaryCardData> _buildCards() => [
        _SummaryCardData(
          label: 'live_sales_report.total_value'.tr(),
          value: _formatNum(totals.value),
          icon: Icons.payments_rounded,
          gradient: const [Color(0xff2E9E4F), Color(0xff5BC272)],
        ),
        _SummaryCardData(
          label: 'live_sales_report.total_cost'.tr(),
          value: _formatNum(totals.cost),
          icon: Icons.account_balance_wallet_rounded,
          gradient: const [Color(0xffD63B3B), Color(0xffE96A6A)],
        ),
        _SummaryCardData(
          label: 'live_sales_report.total_profit'.tr(),
          value: _formatNum(totals.profit),
          icon: Icons.show_chart_rounded,
          gradient: const [Color(0xffEF8D1E), Color(0xffF5AE4F)],
        ),
        _SummaryCardData(
          label: 'live_sales_report.total_qty'.tr(),
          value: _formatNum(totals.qty),
          icon: Icons.view_in_ar_rounded,
          gradient: const [Color(0xff1F63D6), Color(0xff4E8BEF)],
        ),
        _SummaryCardData(
          label: 'live_sales_report.profit_ratio'.tr(),
          value: '${_formatNum(totals.profitRatio)}%',
          icon: Icons.percent_rounded,
          gradient: const [Color(0xff5A5F68), Color(0xff7C828C)],
        ),
        _SummaryCardData(
          label: 'live_sales_report.profit_of_cost_ratio'.tr(),
          value: '${_formatNum(totals.profitOfCost)}%',
          icon: Icons.percent_rounded,
          gradient: const [Color(0xff23272F), Color(0xff3A4049)],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final cards = _buildCards();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 5.w,
        mainAxisSpacing: 5.h,
        childAspectRatio: 1.75,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => _SummaryCard(data: cards[index]),
    );
  }
}

class _SummaryCardData {
  final String label;
  final String value;
  final IconData icon;
  final List<Color> gradient;

  const _SummaryCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
  });
}

class _SummaryCard extends StatelessWidget {
  final _SummaryCardData data;

  const _SummaryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        gradient: LinearGradient(
          colors: data.gradient,
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        boxShadow: [
          BoxShadow(
            color: data.gradient.first.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 33.w,
            height: 33.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(data.icon, color: Colors.white, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  data.value,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
