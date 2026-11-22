import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../invoice_profit_imports.dart';
import '../widget/customer_search_picker_dialog.dart';
import '../widget/filter_conflict_dialog.dart';
import '../widget/invoice_profit_advanced_options.dart';
import '../widget/invoice_profit_basic_filters_form.dart';
import '../widget/invoice_profit_filter_actions.dart';
import '../widget/invoice_profit_lookup_pickers.dart';
import '../widget/report_filter_layout.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

class InvoiceProfitBasicFiltersScreen extends StatefulWidget {
  const InvoiceProfitBasicFiltersScreen({super.key});

  @override
  State<InvoiceProfitBasicFiltersScreen> createState() =>
      _InvoiceProfitBasicFiltersScreenState();
}

class _InvoiceProfitBasicFiltersScreenState
    extends State<InvoiceProfitBasicFiltersScreen> {
  // UI-004: default to the current month (was a fixed demo range).
  DateTime fromDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime toDate = DateTime.now();
  int? selectedParentAccountId;
  int? selectedCustomerId;
  int? selectedBillSourceId;
  List<int> selectedBsrCodes = [];
  InvoiceProfitAdvancedOptions _options = const InvoiceProfitAdvancedOptions();

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllLookups();
      _setDefaultSelections();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadAllLookups() {
    context.read<ParentAccountsBloc>().add(LoadParentAccounts());
    context.read<CustomersBloc>().add(const LoadCustomers());
    context.read<EmployeesBloc>().add(const LoadEmployees());
    context.read<CostCentersBloc>().add(LoadCostCenters());
    context.read<CurrenciesBloc>().add(LoadCurrencies());
    context.read<UsersBloc>().add(LoadUsers());
    context.read<BranchesBloc>().add(LoadBranches());
    context.read<PayWaysBloc>().add(LoadPayWays());
    context.read<BillSourcesBloc>().add(LoadBillSources());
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
    context
        .read<ParentAccountsBloc>()
        .add(SelectParentAccount(parentAccountId: 0));
  }

  void _clearCustomer() {
    selectedCustomerId = null;
    context.read<CustomersBloc>().add(SelectCustomer(customerId: 0));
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
    logger(const JsonEncoder.withIndent('  ').convert(request.toJson()));
    context
        .read<InvoiceProfitBloc>()
        .add(LoadInvoiceProfitReport(request: request));
  }

  void _resetFilters() {
    final now = DateTime.now();
    setState(() {
      selectedParentAccountId = null;
      selectedCustomerId = null;
      selectedBillSourceId = null;
      selectedBsrCodes = [];
      _options = const InvoiceProfitAdvancedOptions();
      fromDate = DateTime(now.year, 1, 1);
      toDate = now;
    });
    context.read<EmployeesBloc>().add(const LoadEmployees());
    context.read<CostCentersBloc>().add(LoadCostCenters());
    context.read<CurrenciesBloc>().add(LoadCurrencies());
    context.read<UsersBloc>().add(LoadUsers());
    context.read<BranchesBloc>().add(LoadBranches());
    context.read<PayWaysBloc>().add(LoadPayWays());
    _setDefaultSelections();
  }

  void _onParentAccountTap() {
    void pick() => showParentAccountLookupPicker(
          context,
          onSelected: (id) => selectedParentAccountId = id,
        );
    if (selectedCustomerId == null || selectedCustomerId == 0) return pick();
    showFilterConflictDialog(
      context,
      message: "cannot_select_account_with_client".tr(),
      onConfirm: () {
        _clearCustomer();
        Navigator.pop(context);
        pick();
      },
    );
  }

  void _onCustomerTap() {
    void pick() => showCustomerSearchPicker(
          context,
          searchController: _searchController,
          onSelected: (id) => selectedCustomerId = id,
        );
    if (selectedParentAccountId == null || selectedParentAccountId == 0) {
      return pick();
    }
    showFilterConflictDialog(
      context,
      message: "cannot_select_client_with_account".tr(),
      onConfirm: () {
        _clearParentAccount();
        Navigator.pop(context);
        pick();
      },
    );
  }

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

  void _onReportStateChanged(
    BuildContext context,
    BaseState<InvoiceProfitResponseModel> state,
  ) {
    if (state.status == Status.failure) {
      AppSnackBar.show(context, state.errorMessage ?? "error_occurred".tr(),
          type: AppSnackBarType.error);
    } else if (state.status == Status.success && state.data != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InvoiceProfitResultsScreen(reportData: state.data!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BillSourcesBloc, BillSourcesState>(
          listener: (_, __) => _setDefaultSelections(),
        ),
        BlocListener<InvoiceProfitBloc, BaseState<InvoiceProfitResponseModel>>(
          listener: _onReportStateChanged,
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: GradientAppBar(
          title: "invoice_profits".tr(),
          subtitle: "basic_filters".tr(),
          onBack: () => Navigator.of(context).maybePop(),
          accentIcon: const ReportAccentIcon(
            icon: Icons.receipt_long,
            color: AppColors.orange,
          ),
        ),
        body: Stack(
          children: [
            InvoiceProfitBasicFiltersForm(
              fromDate: fromDate,
              toDate: toDate,
              onFromDateChanged: (d) => setState(() => fromDate = d),
              onToDateChanged: (d) => setState(() => toDate = d),
              onParentAccountTap: _onParentAccountTap,
              onCustomerTap: _onCustomerTap,
              onBillSourceTap: _onBillSourceTap,
              onAdvancedTap: _openAdvancedFilters,
            ),
            BlocBuilder<InvoiceProfitBloc,
                BaseState<InvoiceProfitResponseModel>>(
              buildWhen: (p, c) =>
                  (p.status == Status.loading) != (c.status == Status.loading),
              builder: (_, state) => state.status == Status.loading
                  ? const Positioned.fill(child: AppLoadingOverlay())
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: FilterBottomBar(
          primaryLabel: "view_report".tr(),
          secondaryLabel: "reset".tr(),
          onSecondary: _resetFilters,
          onPrimary: _applyFilters,
        ),
      ),
    );
  }
}
