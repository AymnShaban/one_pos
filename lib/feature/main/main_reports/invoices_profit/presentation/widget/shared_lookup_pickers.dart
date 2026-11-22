import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import 'lookup_picker_dialog.dart';

bool _isArabic(BuildContext context) => context.locale.languageCode == 'ar';

void showEmployeeLookupPicker(BuildContext context) {
  final bloc = context.read<EmployeesBloc>();
  final state = bloc.state;
  showLookupPicker<EmployeeModel>(
    context: context,
    title: "select_rep".tr(),
    items: state.employees,
    isSelected: (item) => state.selectedEmployeeId == item.empId,
    titleBuilder: (item) => item.empName,
    onSelected: (item) => bloc.add(SelectEmployee(employeeId: item.empId)),
  );
}

void showCostCenterLookupPicker(BuildContext context) {
  final bloc = context.read<CostCentersBloc>();
  final state = bloc.state;
  showLookupPicker<CostCenterModel>(
    context: context,
    title: "select_cost_center".tr(),
    items: state.costCenters,
    isSelected: (item) => state.selectedCostCenterId == item.coID,
    titleBuilder: (item) => _isArabic(context)
        ? item.codeAndArabicName
        : item.codeAndEnglishName,
    subtitleBuilder: (item) => item.coName,
    onSelected: (item) => bloc.add(SelectCostCenter(costCenterId: item.coID)),
  );
}

void showCurrencyLookupPicker(
  BuildContext context, {
  bool includeExchangeRate = true,
}) {
  final bloc = context.read<CurrenciesBloc>();
  final state = bloc.state;
  showLookupPicker<CurrencyModel>(
    context: context,
    title: "select_currency".tr(),
    items: state.currencies,
    isSelected: (item) => state.selectedCurrencyId == item.currencyID,
    titleBuilder: (item) =>
        _isArabic(context) ? item.currencyName : item.currencyEName,
    onSelected: (item) => bloc.add(
      includeExchangeRate
          ? SelectCurrency(currencyId: item.currencyID, exchangeRate: item.rate)
          : SelectCurrency(currencyId: item.currencyID),
    ),
  );
}

void showBranchLookupPicker(BuildContext context) {
  final bloc = context.read<BranchesBloc>();
  final state = bloc.state;
  showLookupPicker<BranchModel>(
    context: context,
    title: "select_branch".tr(),
    items: state.branches,
    // UI-008: compare ids (was BranchModel? == int → never selected).
    isSelected: (item) => state.selectedBranch?.id == item.id,
    titleBuilder: (item) => _isArabic(context) ? item.braName : item.braEName,
    subtitleBuilder: (item) => item.braCode,
    onSelected: (item) => bloc.add(UpdateBranchesSelection.single(item.id)),
  );
}
