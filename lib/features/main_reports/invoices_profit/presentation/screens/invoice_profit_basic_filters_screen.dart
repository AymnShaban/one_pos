import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import '../widgets/invoice_profit_advanced_options.dart';
import '../widgets/invoice_profit_basic_filters_form.dart';
import '../widgets/invoice_profit_filter_actions.dart';
import '../widgets/customer_search_picker_dialog.dart';
import '../widgets/filter_conflict_dialog.dart';
import '../widgets/invoice_profit_lookup_pickers.dart';
import '../printing/invoice_profit_filters.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

typedef _ReportState = BaseState<InvoiceProfitResponseModel>;

class InvoiceProfitBasicFiltersScreen extends StatefulWidget {
  const InvoiceProfitBasicFiltersScreen({super.key});

  @override
  State<InvoiceProfitBasicFiltersScreen> createState() =>
      _InvoiceProfitBasicFiltersScreenState();
}

class _InvoiceProfitBasicFiltersScreenState
    extends State<InvoiceProfitBasicFiltersScreen> {
  DateTime fromDate = ReportPeriod.yearToDateStart();
  DateTime toDate = ReportPeriod.yearToDateEnd();
  int? selectedParentAccountId;
  int? selectedCustomerId;
  int? selectedBillSourceId;
  List<int> selectedBsrCodes = [];
  InvoiceProfitAdvancedOptions _options = const InvoiceProfitAdvancedOptions();
  DocumentReportFilters? _sentFilters;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInvoiceProfitLookups(context);
      _setDefaultSelections();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setDefaultSelections() {
    final bloc = context.read<BillSourcesBloc>();
    final state = bloc.state;
    if (state.status == Status.success &&
        state.billSources.isNotEmpty &&
        selectedBillSourceId == null) {
      final first = state.billSources.first;
      selectedBillSourceId = first.code == 0 ? 0 : first.code;
      bloc.add(SelectBillSource(billSourceId: selectedBillSourceId!));
    }
  }

  void _clearParentAccount() {
    selectedParentAccountId = null;
    context.read<ParentAccountsBloc>().add(
      const SelectParentAccount(parentAccountId: 0),
    );
  }

  void _clearCustomer() {
    selectedCustomerId = null;
    context.read<CustomersBloc>().add(const SelectCustomer(customerId: 0));
  }

  bool _validateSelections() {
    final hasAccount =
        selectedParentAccountId != null && selectedParentAccountId != 0;
    final hasCustomer = selectedCustomerId != null && selectedCustomerId != 0;
    if (!hasAccount || !hasCustomer) return true;
    showFilterConflictDialog(
      context,
      message: "cannot_select_account_and_client".tr(),
      onConfirm: () {
        _clearParentAccount();
        _clearCustomer();
        Navigator.of(context).pop();
      },
    );
    return false;
  }

  void _applyFilters() {
    if (!_validateSelections()) return;
    final request = buildInvoiceProfitRequest(
      context,
      fromDate: fromDate,
      toDate: toDate,
      options: _options,
      customerId: selectedCustomerId,
      parentAccountId: selectedParentAccountId,
      selectedBsrCodes: selectedBsrCodes,
    );
    _sentFilters = InvoiceProfitFilters.capture(
      context,
      fromDate: fromDate,
      toDate: toDate,
      options: _options,
      selectedBsrCodes: selectedBsrCodes,
    );
    logger(const JsonEncoder.withIndent('  ').convert(request.toJson()));
    context.read<InvoiceProfitBloc>().add(
      LoadInvoiceProfitReport(request: request),
    );
  }

  void _resetFilters() {
    setState(() {
      selectedParentAccountId = null;
      selectedCustomerId = null;
      selectedBillSourceId = null;
      selectedBsrCodes = [];
      _options = const InvoiceProfitAdvancedOptions();
      fromDate = ReportPeriod.yearToDateStart();
      toDate = ReportPeriod.yearToDateEnd();
    });
    loadInvoiceProfitLookups(
      context,
      includeSelectionLookups: false,
      forceRefresh: true,
    );
    _setDefaultSelections();
  }

  void _pickExclusive({
    required int? otherSelection,
    required String conflictMessage,
    required VoidCallback clearOther,
    required VoidCallback pick,
  }) {
    if (otherSelection == null || otherSelection == 0) return pick();
    showFilterConflictDialog(
      context,
      message: conflictMessage.tr(),
      onConfirm: () {
        clearOther();
        Navigator.pop(context);
        pick();
      },
    );
  }

  void _onParentAccountTap() => _pickExclusive(
    otherSelection: selectedCustomerId,
    conflictMessage: "cannot_select_account_with_client",
    clearOther: _clearCustomer,
    pick: () => showParentAccountLookupPicker(
      context,
      onSelected: (id) => selectedParentAccountId = id,
    ),
  );

  void _onCustomerTap() => _pickExclusive(
    otherSelection: selectedParentAccountId,
    conflictMessage: "cannot_select_client_with_account",
    clearOther: _clearParentAccount,
    pick: () => showCustomerSearchPicker(
      context,
      searchController: _searchController,
      onSelected: (id) => selectedCustomerId = id,
    ),
  );

  void _onBillSourceTap() {
    showBillSourceLookupPicker(
      context,
      onSelected: (code) => selectedBillSourceId = code == 0 ? null : code,
    );
  }

  Future<void> _openAdvancedFilters() async {
    final resultMap = await pushInvoiceProfitAdvancedFilters(context, _options);
    if (resultMap == null) return;
    _options = InvoiceProfitAdvancedOptions.fromResult(resultMap);
    selectedBsrCodes = resultMap['bsrCodes'] ?? <int>[];
  }

  static bool _isLoading(_ReportState state) => state.status == Status.loading;

  void _onReportStateChanged(BuildContext context, _ReportState state) {
    if (state.status == Status.failure) {
      AppSnackBar.show(
        context,
        state.errorMessage ?? "error_occurred".tr(),
        type: AppSnackBarType.error,
      );
    } else if (state.status == Status.success && state.data != null) {
      InvoiceProfitFilters.openResults(context, state.data!, _sentFilters);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BillSourcesBloc, BillSourcesState>(
          listener: (_, __) => _setDefaultSelections(),
        ),
        BlocListener<InvoiceProfitBloc, _ReportState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onReportStateChanged,
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: "invoice_profits".tr(),
          subtitle: "basic_filters".tr(),
          icon: Icons.receipt_long,
          accentColor: AppColors.orange,
        ),
        body: ReportLoadingBody<InvoiceProfitBloc, _ReportState>(
          isLoading: _isLoading,
          child: InvoiceProfitBasicFiltersForm(
            fromDate: fromDate,
            toDate: toDate,
            onFromDateChanged: (d) => setState(() => fromDate = d),
            onToDateChanged: (d) => setState(() => toDate = d),
            onParentAccountTap: _onParentAccountTap,
            onCustomerTap: _onCustomerTap,
            onBillSourceTap: _onBillSourceTap,
            onAdvancedTap: _openAdvancedFilters,
          ),
        ),
        bottomNavigationBar:
            BlocSelector<InvoiceProfitBloc, _ReportState, bool>(
              selector: _isLoading,
              builder: (_, isLoading) => FilterBottomBar(
                primaryLabel: "view_report".tr(),
                secondaryLabel: "reset".tr(),
                isLoading: isLoading,
                onSecondary: _resetFilters,
                onPrimary: _applyFilters,
              ),
            ),
      ),
    );
  }
}
