import 'package:easy_localization/easy_localization.dart';

import '../../../../core/di/services_imports.dart';
import '../../customer_account_imports.dart';
import '../../data/models/report_source_request_model.dart';
import '../manager/customer_account_bloc/customer_account_event.dart';
import '../widgets/statement_account_selectors.dart';
import '../../../main_reports/shared/presentation/widgets/report_date_range_fields.dart';
import '../../../main_reports/shared/presentation/widgets/report_filter_layout.dart';
import '../widgets/statement_report_sources_field.dart';
import '../widgets/statement_summary_info.dart';
import '../printing/statement_print_job.dart';
import '../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;
import 'customer_account_statement_details_screen.dart';

typedef _StatementState =
    BaseState<List<CustomerAccountStatementResponseModel>>;

class ClientStatementScreen extends StatelessWidget {
  const ClientStatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MainAccountsBloc>(
          create: (_) =>
              getIt<MainAccountsBloc>()..add(const LoadMainAccounts()),
        ),
        BlocProvider<CustomerSupplierBloc>(
          create: (_) =>
              getIt<CustomerSupplierBloc>()..add(const LoadCustomerSuppliers()),
        ),
        BlocProvider<CustomerStatementReportBloc>(
          create: (_) => getIt<CustomerStatementReportBloc>(),
        ),
        BlocProvider<CustomerAccountReportSourceBloc>(
          create: (_) =>
              getIt<CustomerAccountReportSourceBloc>()
                ..add(const LoadCustomerAccountReportSources()),
        ),
      ],
      child: const ClientStatementFiltersScreen(),
    );
  }
}

class ClientStatementFiltersScreen extends StatefulWidget {
  const ClientStatementFiltersScreen({super.key});

  @override
  State<ClientStatementFiltersScreen> createState() =>
      _ClientStatementFiltersScreenState();
}

class _ClientStatementFiltersScreenState
    extends State<ClientStatementFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;

  MainAccountModel? selectedMainAccount;
  CustomerSupplierModel? selectedFromCustomer;
  CustomerSupplierModel? selectedToCustomer;
  DocumentReportFilters? _sentFilters;

  @override
  void initState() {
    super.initState();
    fromDate = ReportPeriod.yearToDateStart();
    toDate = ReportPeriod.yearToDateEnd();
  }

  static bool _isLoading(_StatementState state) =>
      state.status == Status.loading;

  void _applyFilters() {
    if (selectedFromCustomer == null || selectedToCustomer == null) {
      context.showErrorMessage('please_select_customer'.tr());
      return;
    }

    final sourceState = context.read<CustomerAccountReportSourceBloc>().state;
    final selectedSources = sourceState.items
        .where((item) => sourceState.selectedItems.contains(item.value))
        .map(
          (item) => ReportSourceModel(
            value: item.value,
            text: item.text,
            checked: true,
          ),
        )
        .toList();

    final request = CustomerStatementRequestModel.create(
      fromAccountId: selectedFromCustomer!.acId.toString(),
      toAccountId: selectedToCustomer!.acId.toString(),
      fromDate: fromDate,
      toDate: toDate,
      mainAccountId: selectedMainAccount?.acId.toString(),
      currencyId: '1',
      cultureName: NetworkConfig.requestLanguage,
      reportSources: selectedSources.isNotEmpty ? selectedSources : null,
    );

    _sentFilters = StatementPrintJob.filters(
      fromDate: fromDate,
      toDate: toDate,
      mainAccount: selectedMainAccount?.displayName,
      fromAccount: selectedFromCustomer?.displayName,
      toAccount: selectedToCustomer?.displayName,
      sources: selectedSources.map((s) => s.text).toList(),
    );
    context.read<CustomerStatementReportBloc>().add(
      LoadCustomerStatementReport(request: request),
    );
  }

  void _onStatementStateChanged(BuildContext context, _StatementState state) {
    if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_statement'.tr(),
      );
      return;
    }
    if (state.status != Status.success) return;

    final data = state.data;
    if (data == null || data.isEmpty) {
      context.showErrorMessage('no_data_found'.tr());
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ClientStatementResultsScreen(
          statements: data,
          fromDate: fromDate,
          toDate: toDate,
          filters: _sentFilters,
          autoPrint: true,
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
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: 'client_statement'.tr(),
          subtitle: 'select_accounts_and_period'.tr(),
          icon: Icons.account_balance_wallet,
        ),
        body: ReportLoadingBody<CustomerStatementReportBloc, _StatementState>(
          isLoading: _isLoading,
          message: 'loading_statement'.tr(),
          child: _buildBody(),
        ),
        floatingActionButton:
            BlocSelector<CustomerStatementReportBloc, _StatementState, bool>(
              selector: _isLoading,
              builder: (_, isLoading) => ReportViewFab(
                isLoading: isLoading,
                onPressed: _applyFilters,
                label: 'view_statement'.tr(),
              ),
            ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _buildBody() {
    final gap = SizedBox(height: 12.h);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportFilterSectionLabel('period'.tr()),
          ReportDateRangeRow(
            fromDate: fromDate,
            toDate: toDate,
            onFromChanged: (date) => setState(() => fromDate = date),
            onToChanged: (date) => setState(() => toDate = date),
          ),
          gap,
          ReportFilterSectionLabel('main_account'.tr()),
          StatementMainAccountSelector(
            selectedAccount: selectedMainAccount,
            onSelected: (account) =>
                setState(() => selectedMainAccount = account),
            onClear: () => setState(() => selectedMainAccount = null),
          ),
          gap,
          ReportFilterSectionLabel('customer_range'.tr()),
          StatementCustomerRangeSelector(
            fromCustomer: selectedFromCustomer,
            toCustomer: selectedToCustomer,
            onFromSelected: (customer) =>
                setState(() => selectedFromCustomer = customer),
            onToSelected: (customer) =>
                setState(() => selectedToCustomer = customer),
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
          SizedBox(height: 72.h),
        ],
      ),
    );
  }
}
