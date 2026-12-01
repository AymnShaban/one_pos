import 'package:easy_localization/easy_localization.dart';
import '../../branch_profit_import.dart';
import '../../../shared/presentation/widgets/report_filter_layout.dart';
import '../printing/branch_profit_print_job.dart';
import 'branch_profit_results_screen.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;

typedef _ReportState = BaseState<BranchProfitResponseModel>;

class BranchProfitScreen extends StatelessWidget {
  const BranchProfitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BranchesBloc>(create: (_) => getIt<BranchesBloc>()),
        BlocProvider<BranchProfitBloc>(
          create: (_) => getIt<BranchProfitBloc>(),
        ),
      ],
      child: const BranchProfitFiltersScreen(),
    );
  }
}

class BranchProfitFiltersScreen extends StatefulWidget {
  const BranchProfitFiltersScreen({super.key});

  @override
  State<BranchProfitFiltersScreen> createState() =>
      _BranchProfitFiltersScreenState();
}

class _BranchProfitFiltersScreenState extends State<BranchProfitFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;
  late DateTime dailyFrom;
  late DateTime dailyTo;

  bool byAccount = false;
  bool orderByBranch = true;
  bool showExpenses = false;
  bool analysis = false;
  bool postedOnly = false;
  bool profitFromLastPrice = false;
  bool groupByBranch = false;
  bool dailySalesEnabled = false;
  DocumentReportFilters? _sentFilters;

  @override
  void initState() {
    super.initState();
    context.read<BranchesBloc>().add(const LoadBranches());
    final now = DateTime.now();
    fromDate = ReportPeriod.yearToDateStart();
    toDate = ReportPeriod.yearToDateEnd();
    dailyFrom = DateTime(now.year, now.month, now.day);
    dailyTo = DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  static bool _isLoading(_ReportState state) => state.status == Status.loading;

  void _applyFilters() {
    final branchState = context.read<BranchesBloc>().state;

    if (branchState.selectedBranchIds.isEmpty) {
      context.showErrorMessage('please_select_branches'.tr());
      return;
    }

    final request = BranchProfitRequestModel.create(
      fromDate: fromDate,
      toDate: toDate,
      dailyFrom: dailySalesEnabled ? dailyFrom : null,
      dailyTo: dailySalesEnabled ? dailyTo : null,
      branchIDs: branchState.selectedBranchIds.toList(),
      byAccount: byAccount,
      showExpenses: showExpenses,
      analysis: analysis,
      postedOnly: postedOnly,
      profitFromLastPrice: profitFromLastPrice,
      orderByBranch: orderByBranch,
      groupByBranch: groupByBranch,
    );

    _sentFilters = BranchProfitPrintJob.capture(
      context,
      fromDate: fromDate,
      toDate: toDate,
      byAccount: byAccount,
      orderByBranch: orderByBranch,
      dailyFrom: dailySalesEnabled ? dailyFrom : null,
      dailyTo: dailySalesEnabled ? dailyTo : null,
      options: BranchProfitOptions(
        byAccount: byAccount,
        showExpenses: showExpenses,
        analysis: analysis,
        postedOnly: postedOnly,
        profitFromLastPrice: profitFromLastPrice,
        orderByBranch: orderByBranch,
        groupByBranch: groupByBranch,
      ),
    );
    context.read<BranchProfitBloc>().add(
      LoadBranchProfitReport(request: request),
    );
  }

  void _onReportStateChanged(BuildContext context, _ReportState state) {
    if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_report'.tr(),
      );
      return;
    }
    if (state.status != Status.success) return;
    final data = state.data;
    if (data == null || (data.rows.isEmpty && data.analysisRows.isEmpty)) {
      context.showErrorMessage('no_data_found'.tr());
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BranchProfitResultsScreen(
          data: data,
          fromDate: fromDate,
          toDate: toDate,
          filters: _sentFilters,
          autoPrint: true,
        ),
      ),
    );
  }

  void _onOptionsChanged(BranchProfitOptions newOptions) {
    setState(() {
      showExpenses = newOptions.showExpenses;
      analysis = newOptions.analysis;
      postedOnly = newOptions.postedOnly;
      profitFromLastPrice = newOptions.profitFromLastPrice;
      groupByBranch = newOptions.groupByBranch;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BranchProfitBloc, _ReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: 'home.branch_profit'.tr(),
          subtitle: 'home.branch_profit_subtitle'.tr(),
          icon: Icons.account_balance_wallet,
        ),
        body: ReportLoadingBody<BranchProfitBloc, _ReportState>(
          isLoading: _isLoading,
          child: _buildBody(),
        ),
        floatingActionButton:
            BlocSelector<BranchProfitBloc, _ReportState, bool>(
              selector: _isLoading,
              builder: (_, isLoading) =>
                  ReportViewFab(isLoading: isLoading, onPressed: _applyFilters),
            ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _buildBody() {
    final gap = SizedBox(height: 8.h);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 80.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateRangeSection(
            fromDate: fromDate,
            toDate: toDate,
            onFromDateChanged: (date) => setState(() => fromDate = date),
            onToDateChanged: (date) => setState(() => toDate = date),
          ),
          gap,
          const BranchSelectionSection(),
          gap,
          ReportTwoColumnRow(
            stackBelowWidth: 330,
            spacing: 8.w,
            start: BranchProfitChoiceSection(
              titleKey: 'display_level',
              trueLabelKey: 'by_account',
              falseLabelKey: 'by_cost_center',
              value: byAccount,
              onChanged: (value) => setState(() => byAccount = value),
            ),
            end: BranchProfitChoiceSection(
              titleKey: 'order_by',
              trueLabelKey: 'order_by_branch',
              falseLabelKey: 'order_by_month',
              value: orderByBranch,
              onChanged: (value) => setState(() => orderByBranch = value),
            ),
          ),
          gap,
          DailySalesSection(
            isEnabled: dailySalesEnabled,
            dailyFrom: dailyFrom,
            dailyTo: dailyTo,
            onEnabledChanged: (value) =>
                setState(() => dailySalesEnabled = value),
            onDailyFromChanged: (date) => setState(() => dailyFrom = date),
            onDailyToChanged: (date) => setState(() => dailyTo = date),
          ),
          gap,
          OptionsSection(
            options: BranchProfitOptions(
              byAccount: byAccount,
              showExpenses: showExpenses,
              analysis: analysis,
              postedOnly: postedOnly,
              profitFromLastPrice: profitFromLastPrice,
              orderByBranch: orderByBranch,
              groupByBranch: groupByBranch,
            ),
            onChanged: _onOptionsChanged,
          ),
        ],
      ),
    );
  }
}
