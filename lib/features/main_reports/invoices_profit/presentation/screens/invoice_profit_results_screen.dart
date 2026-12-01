import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import '../widgets/invoice_profit_card.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/invoice_profit_print_job.dart';

class InvoiceProfitResultsScreen extends StatelessWidget {
  final InvoiceProfitResponseModel reportData;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const InvoiceProfitResultsScreen({
    super.key,
    required this.reportData,
    this.filters,
    this.autoPrint = false,
  });

  static String dateRangeLabel(
    DocumentReportFilters? filters,
    List<InvoiceProfitItem> invoices,
  ) {
    if (filters != null) {
      String f(DateTime d) =>
          '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year}';
      return '${f(filters.fromDate)} - ${f(filters.toDate)}';
    }
    final dates = [
      for (final inv in invoices)
        if (inv.dateDisplay.trim().isNotEmpty) inv.dateDisplay.trim(),
    ];
    if (dates.isEmpty) return '';
    return dates.first == dates.last
        ? dates.first
        : '${dates.first} - ${dates.last}';
  }

  @override
  Widget build(BuildContext context) {
    final data = reportData;
    final invoices = data.rows;
    final recordCount = invoices.length;
    final finalSum = data.finalSum;
    final dateRange = dateRangeLabel(filters, invoices);

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "invoice_profits".tr(),
        subtitle: dateRange.isEmpty ? null : "${"from".tr()} $dateRange",
        icon: Icons.receipt_long,
        accentColor: AppColors.orange,
        actions: [
          DocumentPrintActions(
            autoPrint: autoPrint,
            jobFactory: (c) => InvoiceProfitPrintJob.build(
              ReportPrintHelpers.context(c),
              report: reportData,
              filters:
                  filters ??
                  DocumentReportFilters(
                    fromDate: DateTime.now(),
                    toDate: DateTime.now(),
                  ),
            ),
          ),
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
                    leading: dateRange,
                    badge: "$recordCount ${"records".tr()}",
                  ),
                  KpiGrid(
                    items: [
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
                        valueColor: finalSum < 0
                            ? AppColors.red
                            : AppColors.teal,
                      ),
                    ],
                  ),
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
            ReportSummaryValue(formatNumber(data.totalSum, decimals: 3)),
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
