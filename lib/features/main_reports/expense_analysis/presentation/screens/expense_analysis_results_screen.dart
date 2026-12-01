import 'package:easy_localization/easy_localization.dart';
import '../../expense_analysis_imports.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/expense_print_job.dart';

class ExpenseAnalysisResultsScreen extends StatefulWidget {
  final ExpenseReportResponseModel reportData;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const ExpenseAnalysisResultsScreen({
    super.key,
    required this.reportData,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<ExpenseAnalysisResultsScreen> createState() =>
      _ExpenseAnalysisResultsScreenState();
}

class _ExpenseAnalysisResultsScreenState
    extends State<ExpenseAnalysisResultsScreen> {
  static const int _pageSize = 4;

  int visibleCount = _pageSize;
  late AnalysisMonthlyChartData _chartData;
  late List<String> _monthLabels;
  late String _dateRange;
  late String _grandTotalText;

  @override
  void initState() {
    super.initState();
    _prepareReport();
  }

  @override
  void didUpdateWidget(covariant ExpenseAnalysisResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) _prepareReport();
  }

  void _prepareReport() {
    final report = widget.reportData;
    _chartData = AnalysisMonthlyChartData.fromTotals(report.monthlyTotals);
    _monthLabels = _chartData.sortedMonths
        .map(AnalysisMonthFormatter.monthYearFromKey)
        .toList();
    _dateRange = AnalysisMonthFormatter.monthRange(_chartData.sortedMonths);
    _grandTotalText = formatNumber(report.grandTotal, decimals: 3);
  }

  void _showMore() {
    setState(
      () => visibleCount = (visibleCount + _pageSize).clamp(
        0,
        widget.reportData.accounts.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.reportData.accounts;
    final visibleItems = visibleCount < accounts.length
        ? visibleCount
        : accounts.length;

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "expense_analysis_monthly".tr(),
        subtitle: _dateRange,
        icon: Icons.trending_down,
        accentColor: AppColors.red,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => ExpensePrintJob.build(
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
                title: "total_expenses".tr(),
                totalText: _grandTotalText,
                badgeText: "${_chartData.allMonths.length} ${"months".tr()}",
                accentColor: AppColors.red,
                chart: AnalysisMonthlyBarChart(
                  data: _chartData,
                  color: AppColors.red,
                  chartHeight: 36.h,
                  barMaxHeight: 36.h,
                  minBarHeight: 2.0.h,
                  emptyBarHeight: 0,
                  barSpacing: 1.w,
                  labelGap: 6.h,
                  labelFontSize: 8.sp,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList.builder(
              itemCount: visibleItems,
              itemBuilder: (context, index) => ExpenseAccountCard(
                account: accounts[index],
                sortedMonths: _chartData.sortedMonths,
                monthLabels: _monthLabels,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverToBoxAdapter(
              child: visibleCount < accounts.length
                  ? ExpenseShowMoreButton(onPressed: _showMore)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AnalysisTotalBottomBar(
        label: "total_expenses".tr(),
        totalText: _grandTotalText,
        bottomPadding: 18.h,
      ),
    );
  }
}
