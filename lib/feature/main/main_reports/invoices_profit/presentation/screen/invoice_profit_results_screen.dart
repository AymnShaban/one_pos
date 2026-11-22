import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import '../widget/invoice_profit_card.dart';
import '../widget/report_results_widgets.dart';

class InvoiceProfitResultsScreen extends StatefulWidget {
  final InvoiceProfitResponseModel reportData;

  const InvoiceProfitResultsScreen({
    super.key,
    required this.reportData,
  });

  @override
  State<InvoiceProfitResultsScreen> createState() =>
      _InvoiceProfitResultsScreenState();
}

class _InvoiceProfitResultsScreenState
    extends State<InvoiceProfitResultsScreen> {
  late final String _dateRange = _computeDateRange(widget.reportData.rows);

  static String _computeDateRange(List<InvoiceProfitItem> invoices) {
    if (invoices.isEmpty) return '';
    var first = invoices.first.dateDisplay;
    var last = first;
    for (final inv in invoices) {
      final d = inv.dateDisplay;
      if (d.compareTo(first) < 0) first = d;
      if (d.compareTo(last) > 0) last = d;
    }
    return "$first - $last";
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.reportData;
    final invoices = data.rows;
    final recordCount = invoices.length;
    final finalSum = data.finalSum;

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: "invoice_profits".tr(),
        subtitle: "${"from".tr()} $_dateRange",
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppBarIconButton(icon: Icons.print, onTap: () {}),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReportInfoBar(
                    leading: _dateRange,
                    badge: "$recordCount ${"records".tr()}",
                  ),
                  KpiGrid(items: [
                    KpiItem(
                      label: "total".tr(),
                      value: formatNumber(data.totalSum, decimals: 3),
                    ),
                    KpiItem(
                      label: "cost".tr(),
                      value: formatNumber(data.costSum, decimals: 3),
                    ),
                    KpiItem(
                      label: "profits".tr(),
                      value: formatNumber(data.benifitSum, decimals: 3),
                      valueColor: AppColors.teal,
                    ),
                    KpiItem(
                      label: "net_profit".tr(),
                      value: formatNumber(finalSum, decimals: 3),
                      valueColor:
                          finalSum < 0 ? AppColors.red : AppColors.teal,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  ReportListHeader(
                    title: "invoice_detail".tr(),
                    trailing: "$recordCount ${"of".tr()} $recordCount",
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => InvoiceProfitCard(invoice: invoices[index]),
                childCount: invoices.length,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ReportSummaryBar(
        label: "total_summary".tr(),
        trailing: Row(
          children: [
            Text(
              formatNumber(data.totalSum, decimals: 3),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              "${"net".tr()} ${formatNumber(finalSum, decimals: 3)}",
              style: TextStyle(
                color: finalSum < 0 ? AppColors.red : const Color(0xFFF5CAC6),
                fontWeight: FontWeight.bold,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
