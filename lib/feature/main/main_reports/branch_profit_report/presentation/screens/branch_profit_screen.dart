import 'package:easy_localization/easy_localization.dart';
import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../branch_profit_import.dart';
import '../widgets/branch_profit_accent_icon.dart';
import '../widgets/branch_profit_view_report_button.dart';
import 'branch_profit_results_screen.dart';

class BranchProfitScreen extends StatelessWidget {
  const BranchProfitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BranchesBloc>(
          create: (_) => getIt<BranchesBloc>()..add(LoadBranches()),
        ),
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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = DateTime(now.year, now.month, 1);
    toDate = now;
    dailyFrom = DateTime(now.year, now.month, now.day);
    dailyTo = DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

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

    context.read<BranchProfitBloc>().add(
          LoadBranchProfitReport(request: request),
        );
  }

  void _onReportStateChanged(
    BuildContext context,
    BaseState<BranchProfitResponseModel> state,
  ) {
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
    return BlocListener<BranchProfitBloc, BaseState<BranchProfitResponseModel>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: GradientAppBar(
          title: 'home.branch_profit'.tr(),
          subtitle: 'home.branch_profit_subtitle'.tr(),
          onBack: () => Navigator.of(context).maybePop(),
          accentIcon: const BranchProfitAccentIcon(),
        ),
        body: Stack(
          children: [
            _buildBody(),
            _LoadingSelector(
              builder: (isLoading) => isLoading
                  ? const AppLoadingOverlay()
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        floatingActionButton: _LoadingSelector(
          builder: (isLoading) => BranchProfitViewReportButton(
            isLoading: isLoading,
            onPressed: _applyFilters,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateRangeSection(
            fromDate: fromDate,
            toDate: toDate,
            onFromDateChanged: (date) => setState(() => fromDate = date),
            onToDateChanged: (date) => setState(() => toDate = date),
          ),
          SizedBox(height: 8.h),
          const BranchSelectionSection(),
          SizedBox(height: 8.h),
          DisplayLevelSection(
            byAccount: byAccount,
            onChanged: (value) => setState(() => byAccount = value),
          ),
          SizedBox(height: 8.h),
          OrderBySection(
            orderByBranch: orderByBranch,
            onChanged: (value) => setState(() => orderByBranch = value),
          ),
          SizedBox(height: 8.h),
          DailySalesSection(
            isEnabled: dailySalesEnabled,
            dailyFrom: dailyFrom,
            dailyTo: dailyTo,
            onEnabledChanged: (value) =>
                setState(() => dailySalesEnabled = value),
            onDailyFromChanged: (date) => setState(() => dailyFrom = date),
            onDailyToChanged: (date) => setState(() => dailyTo = date),
          ),
          SizedBox(height: 8.h),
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
          SizedBox(height: 25.h),
        ],
      ),
    );
  }
}

class _LoadingSelector extends StatelessWidget {
  final Widget Function(bool isLoading) builder;

  const _LoadingSelector({required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BranchProfitBloc, BaseState<BranchProfitResponseModel>,
        bool>(
      selector: (state) => state.status == Status.loading,
      builder: (context, isLoading) => builder(isLoading),
    );
  }
}
