import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/extension/context_extension.dart';
import '../../../../../core/services/service_locator/services_imports.dart';
import '../../../../../core/widgets/state_views/state_views.dart';
import '../../customer_account_imports.dart';
import '../../data/models/report_source_request_model.dart';
import '../manager/customer_account_bloc/customer_account_event.dart';
import '../widget/statement_account_selectors.dart';
import '../widget/statement_filter_fields.dart';
import '../widget/statement_report_sources_field.dart';
import '../widget/statement_summary_info.dart';
import 'customer_account_statement_details_screen.dart';

typedef _StatementState = BaseState<List<CustomerAccountStatementResponseModel>>;

class ClientStatementScreen extends StatelessWidget {
  const ClientStatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MainAccountsBloc>(
          create: (_) => getIt<MainAccountsBloc>()..add(LoadMainAccounts()),
        ),
        BlocProvider<CustomerSupplierBloc>(
          create: (_) => getIt<CustomerSupplierBloc>()..add(LoadCustomerSuppliers()),
        ),
        BlocProvider<CustomerStatementReportBloc>(
          create: (_) => getIt<CustomerStatementReportBloc>(),
        ),
        BlocProvider<CustomerAccountReportSourceBloc>(
          create: (_) =>
              getIt<CustomerAccountReportSourceBloc>()..add(LoadCustomerAccountReportSources()),
        ),
      ],
      child: const ClientStatementFiltersScreen(),
    );
  }
}

class ClientStatementFiltersScreen extends StatefulWidget {
  const ClientStatementFiltersScreen({super.key});

  @override
  State<ClientStatementFiltersScreen> createState() => _ClientStatementFiltersScreenState();
}

class _ClientStatementFiltersScreenState extends State<ClientStatementFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;

  MainAccountModel? selectedMainAccount;
  CustomerSupplierModel? selectedFromCustomer;
  CustomerSupplierModel? selectedToCustomer;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = DateTime(now.year, now.month, 1);
    toDate = now;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  void _loadInitialData() {
    context.read<MainAccountsBloc>().add(LoadMainAccounts());
    context.read<CustomerSupplierBloc>().add(LoadCustomerSuppliers());
  }

  void _applyFilters() {
    if (selectedFromCustomer == null || selectedToCustomer == null) {
      context.showErrorMessage('please_select_customer'.tr());
      return;
    }

    final sourceState = context.read<CustomerAccountReportSourceBloc>().state;
    final selectedSources = sourceState.items
        .where((item) => sourceState.selectedItems.contains(item.value))
        .map((item) => ReportSourceModel(value: item.value, text: item.text, checked: true))
        .toList();

    final request = CustomerStatementRequestModel.create(
      fromAccountId: selectedFromCustomer!.acId.toString(),
      toAccountId: selectedToCustomer!.acId.toString(),
      fromDate: fromDate,
      toDate: toDate,
      mainAccountId: selectedMainAccount?.acId.toString(),
      currencyId: '1',
      cultureName: 'ar',
      reportSources: selectedSources.isNotEmpty ? selectedSources : null,
    );

    context.read<CustomerStatementReportBloc>().add(LoadCustomerStatementReport(request: request));
  }

  void _onStatementStateChanged(BuildContext context, _StatementState state) {
    if (state.status == Status.failure) {
      context.showErrorMessage(state.errorMessage ?? 'error_loading_statement'.tr());
      return;
    }
    if (state.status != Status.success) return;

    final data = state.data;
    if (data == null || data.isEmpty) {
      context.showErrorMessage('no_data_found'.tr());
      return;
    }

    final firstItem = data.first;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ClientStatementResultsScreen(
          statementData: firstItem,
          fromDate: fromDate,
          toDate: toDate,
          clientName: firstItem.acName ?? 'Client',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustomerStatementReportBloc, _StatementState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStatementStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: GradientAppBar(
          title: 'client_statement'.tr(),
          subtitle: 'select_accounts_and_period'.tr(),
          accentIcon: Container(
            width: 34.w,
            height: 34.h,
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.account_balance_wallet, color: AppColors.white, size: 16.sp),
          ),
        ),
        body: Stack(
          children: [
            _buildBody(),
            BlocSelector<CustomerStatementReportBloc, _StatementState, bool>(
              selector: (state) => state.status == Status.loading,
              builder: (_, isLoading) => isLoading
                  ? AppLoadingOverlay(message: 'loading_statement'.tr())
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        floatingActionButton: BlocSelector<CustomerStatementReportBloc, _StatementState, bool>(
          selector: (state) => state.status == Status.loading,
          builder: (_, isLoading) =>
              StatementViewButton(isLoading: isLoading, onPressed: _applyFilters),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _buildBody() {
    final gap = SizedBox(height: 16.h);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatementSectionLabel(title: 'period'.tr()),
          StatementPeriodSelector(
            fromDate: fromDate,
            toDate: toDate,
            onFromChanged: (date) => setState(() => fromDate = date),
            onToChanged: (date) => setState(() => toDate = date),
          ),
          gap,
          StatementSectionLabel(title: 'main_account'.tr()),
          StatementMainAccountSelector(
            selectedAccount: selectedMainAccount,
            onSelected: (account) => setState(() => selectedMainAccount = account),
            onClear: () => setState(() => selectedMainAccount = null),
          ),
          gap,
          StatementSectionLabel(title: 'customer_range'.tr()),
          StatementCustomerRangeSelector(
            fromCustomer: selectedFromCustomer,
            toCustomer: selectedToCustomer,
            onFromSelected: (customer) => setState(() => selectedFromCustomer = customer),
            onToSelected: (customer) => setState(() => selectedToCustomer = customer),
            onFromClear: () => setState(() => selectedFromCustomer = null),
            onToClear: () => setState(() => selectedToCustomer = null),
          ),
          gap,
          const StatementReportSourcesField(),
          if (selectedFromCustomer != null && selectedToCustomer != null)
            StatementSummaryInfo(
              fromName: selectedFromCustomer?.displayName ?? '',
              toName: selectedToCustomer?.displayName ?? '',
              fromDate: fromDate,
              toDate: toDate,
            ),
        ],
      ),
    );
  }
}
