import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/di/services_imports.dart';
import '../../revenue_analysis_import.dart';
import '../printing/revenue_print_job.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;
import 'package:one_pos/core/widgets/feedback/feedback.dart';

class RevenueAnalysisScreen extends StatelessWidget {
  const RevenueAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RevenueAccountsBloc>(
          create: (_) => getIt<RevenueAccountsBloc>(),
        ),
        BlocProvider<RevenueReportBloc>(
          create: (_) => getIt<RevenueReportBloc>(),
        ),
      ],
      child: const RevenueAnalysisFiltersScreen(),
    );
  }
}

class RevenueAnalysisFiltersScreen extends StatefulWidget {
  const RevenueAnalysisFiltersScreen({super.key});

  @override
  State<RevenueAnalysisFiltersScreen> createState() =>
      _RevenueAnalysisFiltersScreenState();
}

class _RevenueAnalysisFiltersScreenState
    extends State<RevenueAnalysisFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;

  PeriodType periodType = PeriodType.monthly;
  int? selectedAccountId;

  bool showColumnValues = true;
  bool detailedCostCenters = true;
  bool detailedComparison = true;
  DocumentReportFilters? _sentFilters;

  @override
  void initState() {
    super.initState();
    fromDate = ReportPeriod.yearToDateStart();
    toDate = ReportPeriod.yearToDateEnd();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAccounts();
    });
  }

  void _loadAccounts() {
    context.read<RevenueAccountsBloc>().add(const LoadRevenueAccounts());
  }

  void _showError(BuildContext context, String message) {
    AppSnackBar.show(context, message, type: AppSnackBarType.error);
  }

  void _resetFilters() {
    setState(() {
      fromDate = ReportPeriod.yearToDateStart();
      toDate = ReportPeriod.yearToDateEnd();
      periodType = PeriodType.monthly;
      showColumnValues = true;
      detailedCostCenters = true;
      detailedComparison = true;
      selectedAccountId = null;
    });
    context.read<RevenueReportBloc>().add(ClearRevenueReport());
  }

  void _applyFilters() {
    if (selectedAccountId == null) {
      _showError(context, 'please_select_account'.tr());
      return;
    }

    final request = RevenueReportRequestModel(
      mainAcID: selectedAccountId!,
      startDate: fromDate,
      endDate: toDate,
      showDetailedCostCenter: detailedCostCenters,
      coType: periodType.coType,
      coEType: periodType.coEType,
    );

    _sentFilters = RevenuePrintJob.filters(
      fromDate: fromDate,
      toDate: toDate,
      accountName: context
          .read<RevenueAccountsBloc>()
          .state
          .accounts
          .where((a) => a.id == selectedAccountId)
          .firstOrNull
          ?.name,
      periodType: periodType.name,
      detailedCostCenters: detailedCostCenters,
    );
    context.read<RevenueReportBloc>().add(LoadRevenueReport(request: request));
  }

  void _onReportStateChanged(BuildContext context, RevenueReportState state) {
    if (state.status == Status.success && state.reportData != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RevenueAnalysisResultsScreen(
            reportData: state.reportData!,
            filters: _sentFilters,
            autoPrint: true,
          ),
        ),
      );
    } else if (state.status == Status.failure) {
      _showError(context, state.errorMessage ?? 'error_loading_report'.tr());
    }
  }

  static bool _isLoading(RevenueReportState state) =>
      state.status == Status.loading;

  @override
  Widget build(BuildContext context) {
    return BlocListener<RevenueReportBloc, RevenueReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: "revenue_analysis".tr(),
          subtitle: "report_options".tr(),
          icon: Icons.show_chart,
          accentColor: AppColors.teal,
        ),
        body: ReportLoadingBody<RevenueReportBloc, RevenueReportState>(
          isLoading: _isLoading,
          child: _buildBody(),
        ),
        bottomNavigationBar:
            BlocSelector<RevenueReportBloc, RevenueReportState, bool>(
              selector: _isLoading,
              builder: (_, isLoading) => AnalysisFiltersBottomBar(
                isLoading: isLoading,
                onReset: _resetFilters,
                onApply: _applyFilters,
              ),
            ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RevenueAccountSelector(
            selectedAccountId: selectedAccountId,
            onRetry: _loadAccounts,
            onAccountSelected: (id) => setState(() => selectedAccountId = id),
            onClear: () => setState(() => selectedAccountId = null),
          ),
          SizedBox(height: 16.h),
          AnalysisFilterSection(
            title: 'period'.tr(),
            child: ReportDateRangeRow(
              fromDate: fromDate,
              toDate: toDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              onFromChanged: (date) => setState(() => fromDate = date),
              onToChanged: (date) => setState(() => toDate = date),
            ),
          ),
          SizedBox(height: 16.h),
          AnalysisFilterSection(
            title: 'period_type'.tr(),
            child: RevenuePeriodTypeChips(
              selectedType: periodType,
              onChanged: (type) => setState(() => periodType = type),
            ),
          ),
          SizedBox(height: 16.h),
          AnalysisFilterSection(
            title: 'display_options'.tr(),
            child: AnalysisSwitchOptionsCard(
              options: [
                AnalysisSwitchOption(
                  title: 'show_column_values'.tr(),
                  value: showColumnValues,
                  onChanged: (value) =>
                      setState(() => showColumnValues = value),
                ),
                AnalysisSwitchOption(
                  title: 'detailed_cost_centers'.tr(),
                  value: detailedCostCenters,
                  onChanged: (value) =>
                      setState(() => detailedCostCenters = value),
                ),
                AnalysisSwitchOption(
                  title: 'detailed_comparison'.tr(),
                  value: detailedComparison,
                  onChanged: (value) =>
                      setState(() => detailedComparison = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
