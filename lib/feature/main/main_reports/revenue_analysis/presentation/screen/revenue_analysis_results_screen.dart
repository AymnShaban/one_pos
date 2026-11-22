import 'package:easy_localization/easy_localization.dart';

import '../../../expense_analysis/expense_analysis_imports.dart';
import '../../data/models/revenue_report_response_model.dart';

class RevenueAnalysisResultsScreen extends StatefulWidget {
  final RevenueReportResponseModel reportData;

  const RevenueAnalysisResultsScreen({
    super.key,
    required this.reportData,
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
      appBar: GradientAppBar(
        title: "revenue_analysis_monthly".tr(),
        subtitle: _dateRange,
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppBarIconButton(icon: Icons.print, onTap: () {}),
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
