part of '../../live_sales_report_imports.dart';

class _ReportPageCard extends StatelessWidget {
  final SalesMovementsReportPage page;
  final String? headerOverride;

  const _ReportPageCard({required this.page, this.headerOverride});

  List<(String, String)> _stats() => <(String, String)>[
        ('live_sales_report.value'.tr(), page.sumFinalValue),
        ('live_sales_report.sum_cost'.tr(), page.sumBliCost),
        ('live_sales_report.sum_profit'.tr(), page.sumProfit),
        ('live_sales_report.qty'.tr(), page.sumQty),
        ('live_sales_report.sum_profit_ratio'.tr(), page.sumProfitRatio),
        ('live_sales_report.sum_cost_ratio'.tr(), page.sumBliCostRatio),
      ].where((e) => e.$2.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final headerText = (headerOverride != null && headerOverride!.isNotEmpty)
        ? headerOverride!
        : page.cardHeaderText;
    final stats = _stats();
    final hasPaymentMethods = page.paymentMethods.trim().isNotEmpty;
    final showFooterText = page.cardFooterText.isNotEmpty && !hasPaymentMethods;
    final hasPanel = page.rows.isNotEmpty ||
        hasPaymentMethods ||
        page.cardFooterText.isNotEmpty;

    return Container(
      constraints: BoxConstraints(maxHeight: 480.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: const LinearGradient(
          colors: [Color(0xff16307E), Color(0xff2B4CC0)],
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff16307E).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          if (headerText.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 6.h),
              sliver: SliverToBoxAdapter(
                child: Text(
                  headerText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          if (stats.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(18.w, 6.h, 18.w, 16.h),
              sliver: SliverToBoxAdapter(
                child: _HeaderStatsGrid(stats: stats),
              ),
            ),
          if (hasPanel)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(6.w, 0, 6.w, 6.h),
              sliver: DecoratedSliver(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    if (page.rows.isNotEmpty) ...[
                      const SliverToBoxAdapter(child: _RowsTableHeader()),
                      _RowsTableBody(rows: page.rows),
                    ],
                    SliverToBoxAdapter(
                      child: _PaymentMethodChips(raw: page.paymentMethods),
                    ),
                    if (showFooterText)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            page.cardFooterText,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: _liveSalesMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderStatsGrid extends StatelessWidget {
  final List<(String, String)> stats;

  const _HeaderStatsGrid({required this.stats});

  static const int _perRow = 3;

  @override
  Widget build(BuildContext context) {
    final rowCount = (stats.length + _perRow - 1) ~/ _perRow;
    return Column(
      children: [
        for (var r = 0; r < rowCount; r++) ...[
          if (r > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          Row(
            children: [
              for (var i = r * _perRow; i < (r + 1) * _perRow; i++)
                Expanded(
                  child: i < stats.length
                      ? _HeaderStatItem(
                          label: stats[i].$1,
                          value: stats[i].$2,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HeaderStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _HeaderStatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.sp,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
