import 'package:easy_localization/easy_localization.dart';

import '../../../expense_analysis/expense_analysis_imports.dart';
import '../../data/models/revenue_report_response_model.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/revenue_print_job.dart';

class RevenueAnalysisResultsScreen extends StatefulWidget {
  final RevenueReportResponseModel reportData;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const RevenueAnalysisResultsScreen({
    super.key,
    required this.reportData,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<RevenueAnalysisResultsScreen> createState() =>
      _RevenueAnalysisResultsScreenState();
}

class _RevenueAnalysisResultsScreenState
    extends State<RevenueAnalysisResultsScreen> {
  late AnalysisMonthlyChartData _chartData;
  late List<List<MonthValue>> _accountMonths;
  late String _dateRange;
  late String _grandTotalText;

  @override
  void initState() {
    super.initState();
    _prepareReport();
  }

  @override
  void didUpdateWidget(covariant RevenueAnalysisResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) _prepareReport();
  }

  void _prepareReport() {
    final report = widget.reportData;
    final totals = report.monthlyTotals;
    _chartData = AnalysisMonthlyChartData.fromTotals(totals);
    _accountMonths = report.accounts
        .map(
          (account) => account.periodValues.entries
              .map((e) => MonthValue(e.key, e.value))
              .toList(),
        )
        .toList();
    _dateRange = totals.isEmpty
        ? ""
        : "${AnalysisMonthFormatter.monthNameFromKey(totals.keys.first)} - ${AnalysisMonthFormatter.monthNameFromKey(totals.keys.last)}";
    _grandTotalText = formatNumber(report.grandTotal);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.reportData.accounts;

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "revenue_analysis_monthly".tr(),
        subtitle: _dateRange,
        icon: Icons.show_chart,
        accentColor: AppColors.teal,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => RevenuePrintJob.build(
              ReportPrintHelpers.context(c),
              report: widget.reportData,
              filters:
                  widget.filters ??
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
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
            sliver: SliverToBoxAdapter(
              child: AnalysisSummaryCard(
                title: "total_revenue".tr(),
                totalText: _grandTotalText,
                badgeText: "${accounts.length}",
                accentColor: AppColors.teal,
                groupTitleWithTotal: true,
                chart: AnalysisMonthlyBarChart(
                  data: _chartData,
                  color: AppColors.teal,
                  chartHeight: 50.h,
                  barMaxHeight: 36.h,
                  minBarHeight: 6.0,
                  emptyBarHeight: 6.h,
                  barSpacing: 2.w,
                  labelGap: 4.h,
                  labelFontSize: 9.sp,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverList.builder(
              itemCount: accounts.length,
              itemBuilder: (context, index) => ExpandableAccountCard(
                name: accounts[index].accountName,
                code: '',
                total: accounts[index].total,
                months: _accountMonths[index],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AnalysisTotalBottomBar(
        label: "total_7_months".tr(),
        totalText: _grandTotalText,
        bottomPadding: 16.h,
      ),
    );
  }
}
