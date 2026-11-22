import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/services/service_locator/services_imports.dart';
import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../revenue_analysis_import.dart';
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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = DateTime(now.year, 1, 1);
    toDate = now;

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
      final now = DateTime.now();
      fromDate = DateTime(now.year, 1, 1);
      toDate = now;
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

    context.read<RevenueReportBloc>().add(LoadRevenueReport(request: request));
  }

  void _onReportStateChanged(BuildContext context, RevenueReportState state) {
    if (state.status == Status.success && state.reportData != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              RevenueAnalysisResultsScreen(reportData: state.reportData!),
        ),
      );
    } else if (state.status == Status.failure) {
      _showError(context, state.errorMessage ?? 'error_loading_report'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RevenueReportBloc, RevenueReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      buildWhen: (previous, current) =>
          (previous.status == Status.loading) !=
          (current.status == Status.loading),
      builder: (context, state) {
        final isLoading = state.status == Status.loading;
        return Scaffold(
          backgroundColor: AppColors.slateBg,
          appBar: GradientAppBar(
            title: "revenue_analysis".tr(),
            subtitle: "report_options".tr(),
            onBack: () => Navigator.of(context).maybePop(),
            accentIcon: const AnalysisAccentIcon(
              color: AppColors.teal,
              icon: Icons.show_chart,
            ),
          ),
          body: Stack(
            children: [
              _buildBody(),
              if (isLoading) const AppLoadingOverlay(),
            ],
          ),
          bottomNavigationBar: AnalysisFiltersBottomBar(
            isLoading: isLoading,
            onReset: _resetFilters,
            onApply: _applyFilters,
          ),
        );
      },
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
            child: AnalysisDateRangeFields(
              fromDate: fromDate,
              toDate: toDate,
              onFromDateChanged: (date) => setState(() => fromDate = date),
              onToDateChanged: (date) => setState(() => toDate = date),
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
