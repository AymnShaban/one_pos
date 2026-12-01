import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import 'invoice_profit_advanced_options.dart';
import '../../../../../core/localization/app_languages.dart';

final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd', 'en_US');

BillRevenueRequestModel buildInvoiceProfitRequest(
  BuildContext context, {
  required DateTime fromDate,
  required DateTime toDate,
  required InvoiceProfitAdvancedOptions options,
  required int? customerId,
  required int? parentAccountId,
  required List<int> selectedBsrCodes,
}) {
  List<int> finalBsrCodes = selectedBsrCodes;
  final billSourcesState = context.read<BillSourcesBloc>().state;
  if (billSourcesState.isAllSelected) {
    finalBsrCodes = billSourcesState.billSources
        .where((element) => element.code != 0)
        .map((e) => e.code)
        .toList();
  }

  final employeesState = context.read<EmployeesBloc>().state;
  final currenciesState = context.read<CurrenciesBloc>().state;
  final payWaysState = context.read<PayWaysBloc>().state;

  return BillRevenueRequestModel(
    startDate: _apiDateFormat.format(fromDate),
    endDate: _apiDateFormat.format(toDate),
    mode: options.apiMode,
    groupBy: options.apiGroupBy,
    orderBy: options.apiOrderBy,
    currencyID: currenciesState.selectedCurrencyId,
    exchangeRate: currenciesState.selectedExchangeRate ?? 1.0,
    custId: customerId,
    parentAcId: parentAccountId,
    empId: employeesState.selectedEmployeeId != null
        ? int.tryParse(employeesState.selectedEmployeeId!)
        : null,
    costCenterId: context.read<CostCentersBloc>().state.selectedCostCenterId,
    branchId: context.read<BranchesBloc>().state.selectedBranch?.id,
    storeId: null,
    bsrCodes: finalBsrCodes,
    payTypes: payWaysState.selectedPayWay != null
        ? [payWaysState.selectedPayWay!.name_PW]
        : [],
    userName: context.read<UsersBloc>().state.selectedUserName,
    showZeroBillsOnly: options.zeroInvoices,
    filterByDiscount: options.hideDiscount,
    minDiscountPercentage: options.discountPercent == 0.0
        ? null
        : options.discountPercent,
    costFromLastBuy: options.costFromLastPurchase,
    showDisc: !options.hideDiscount,
    showFreeCost: options.freeCost,
    showFreeType: options.freeCost,
    showPrepaid: options.showPaid,
    showRemainder: options.showRemaining,
    showTotalSalesmen: options.totalReps,
    showCustomerBranch: options.showClientBranch,
    showClientBranch: options.showClientBranch,
    showTotalWeight: options.totalWeight,
    language: AppLanguages.backendCode(context.locale.languageCode),
  );
}

Future<Map<String, dynamic>?> pushInvoiceProfitAdvancedFilters(
  BuildContext context,
  InvoiceProfitAdvancedOptions o,
) {
  return Navigator.of(context).push<Map<String, dynamic>>(
    MaterialPageRoute(
      builder: (_) => InvoiceProfitAdvancedFiltersScreen(
        initialViewMode: o.viewMode,
        initialSortBy: o.sortBy,
        initialGroupBy: o.groupBy,
        initialShowRemaining: o.showRemaining,
        initialZeroInvoices: o.zeroInvoices,
        initialCostFromLastPurchase: o.costFromLastPurchase,
        initialFreeCost: o.freeCost,
        initialShowPaid: o.showPaid,
        initialShowClientBranch: o.showClientBranch,
        initialTotalWeight: o.totalWeight,
        initialHideDiscount: o.hideDiscount,
        initialTotalReps: o.totalReps,
        initialDiscountPercent: o.discountPercent,
      ),
    ),
  );
}

void loadInvoiceProfitLookups(
  BuildContext context, {
  bool includeSelectionLookups = true,
  bool forceRefresh = false,
}) {
  if (includeSelectionLookups) {
    context.read<ParentAccountsBloc>().add(
      LoadParentAccounts(forceRefresh: forceRefresh),
    );
    context.read<CustomersBloc>().add(
      LoadCustomers(forceRefresh: forceRefresh),
    );
  }
  context.read<EmployeesBloc>().add(LoadEmployees(forceRefresh: forceRefresh));
  context.read<CostCentersBloc>().add(
    LoadCostCenters(forceRefresh: forceRefresh),
  );
  context.read<CurrenciesBloc>().add(
    LoadCurrencies(forceRefresh: forceRefresh),
  );
  context.read<UsersBloc>().add(LoadUsers(forceRefresh: forceRefresh));
  context.read<BranchesBloc>().add(LoadBranches(forceRefresh: forceRefresh));
  context.read<PayWaysBloc>().add(LoadPayWays(forceRefresh: forceRefresh));
  if (includeSelectionLookups) {
    context.read<BillSourcesBloc>().add(
      LoadBillSources(forceRefresh: forceRefresh),
    );
  }
}
