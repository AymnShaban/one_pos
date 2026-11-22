import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/extension/context_extension.dart';
import '../../../../../../core/services/service_locator/services_imports.dart';
import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../expense_analysis_imports.dart';

class ExpenseAnalysisScreen extends StatelessWidget {
  const ExpenseAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ExpenseAccountsBloc>(
          create: (_) => getIt<ExpenseAccountsBloc>(),
        ),
        BlocProvider<ExpenseReportBloc>(
          create: (_) => getIt<ExpenseReportBloc>(),
        ),
      ],
      child: const ExpenseAnalysisFiltersScreen(),
    );
  }
}

class ExpenseAnalysisFiltersScreen extends StatefulWidget {
  const ExpenseAnalysisFiltersScreen({super.key});

  @override
  State<ExpenseAnalysisFiltersScreen> createState() =>
      _ExpenseAnalysisFiltersScreenState();
}

class _ExpenseAnalysisFiltersScreenState
    extends State<ExpenseAnalysisFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;
  int? selectedAccountId;
  bool showColumnValues = true;
  bool compareToBudget = false;
  bool multiDatabase = false;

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
    context.read<ExpenseAccountsBloc>().add(const LoadExpenseAccounts());
  }

  void _resetFilters() {
    setState(() {
      final now = DateTime.now();
      fromDate = DateTime(now.year, 1, 1);
      toDate = now;
      showColumnValues = true;
      compareToBudget = false;
      multiDatabase = false;
      selectedAccountId = null;
    });
    context.read<ExpenseReportBloc>().add(ClearExpenseReport());
  }

  void _applyFilters() {
    if (selectedAccountId == null) {
      context.showErrorMessage('please_select_account'.tr());
      return;
    }

    context.read<ExpenseReportBloc>().add(
      LoadExpenseReport(
        request: ExpenseReportRequestModel(
          accountId: selectedAccountId!,
          startDate: fromDate,
          endDate: toDate,
        ),
      ),
    );
  }

  void _onReportStateChanged(BuildContext context, ExpenseReportState state) {
    if (state.status == Status.success && state.reportData != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ExpenseAnalysisResultsScreen(reportData: state.reportData!),
        ),
      );
    } else if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_report'.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExpenseReportBloc, ExpenseReportState>(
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
            title: "expense_analysis".tr(),
            subtitle: "report_options".tr(),
            onBack: () => Navigator.of(context).maybePop(),
            accentIcon: const AnalysisAccentIcon(
              color: AppColors.red,
              icon: Icons.trending_down,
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
          ExpenseAccountSelector(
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
                  title: 'compare_to_budget'.tr(),
                  value: compareToBudget,
                  onChanged: (value) => setState(() => compareToBudget = value),
                ),
                AnalysisSwitchOption(
                  title: 'multi_database'.tr(),
                  value: multiDatabase,
                  onChanged: (value) => setState(() => multiDatabase = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
