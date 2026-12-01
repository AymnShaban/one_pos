import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/di/services_imports.dart';
import '../../expense_analysis_imports.dart';
import '../printing/expense_print_job.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;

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
    context.read<ExpenseAccountsBloc>().add(const LoadExpenseAccounts());
  }

  void _resetFilters() {
    setState(() {
      fromDate = ReportPeriod.yearToDateStart();
      toDate = ReportPeriod.yearToDateEnd();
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

    _sentFilters = ExpensePrintJob.filters(
      fromDate: fromDate,
      toDate: toDate,
      accountName: context
          .read<ExpenseAccountsBloc>()
          .state
          .accounts
          .where((a) => a.id == selectedAccountId)
          .firstOrNull
          ?.name,
    );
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
          builder: (_) => ExpenseAnalysisResultsScreen(
            reportData: state.reportData!,
            filters: _sentFilters,
            autoPrint: true,
          ),
        ),
      );
    } else if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_report'.tr(),
      );
    }
  }

  static bool _isLoading(ExpenseReportState state) =>
      state.status == Status.loading;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExpenseReportBloc, ExpenseReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: "expense_analysis".tr(),
          subtitle: "report_options".tr(),
          icon: Icons.trending_down,
          accentColor: AppColors.red,
        ),
        body: ReportLoadingBody<ExpenseReportBloc, ExpenseReportState>(
          isLoading: _isLoading,
          child: _buildBody(),
        ),
        bottomNavigationBar:
            BlocSelector<ExpenseReportBloc, ExpenseReportState, bool>(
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
          ExpenseAccountSelector(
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
