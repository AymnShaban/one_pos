import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';

bool _isArabic(BuildContext context) => context.locale.languageCode == 'ar';

class EmployeeFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const EmployeeFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmployeesBloc, EmployeesState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedEmployee != null) {
          displayValue = state.selectedEmployee!.empName;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "rep".tr(),
          value: displayValue,
          placeholder: "select_rep".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class CostCenterFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const CostCenterFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CostCentersBloc, CostCentersState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success &&
            state.selectedCostCenter != null) {
          displayValue = _isArabic(context)
              ? state.selectedCostCenter!.codeAndArabicName
              : state.selectedCostCenter!.codeAndEnglishName;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "cost_center".tr(),
          value: displayValue,
          placeholder: "select_cost_center".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class CurrencyFilterField extends StatelessWidget {
  final VoidCallback onTap;
  final IconData trailingIcon;

  const CurrencyFilterField({
    super.key,
    required this.onTap,
    this.trailingIcon = Icons.search,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrenciesBloc, CurrenciesState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedCurrency != null) {
          displayValue = _isArabic(context)
              ? state.selectedCurrency!.currencyName
              : state.selectedCurrency!.currencyEName;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "currency".tr(),
          value: displayValue,
          placeholder: "select_currency".tr(),
          trailingIcon: trailingIcon,
          onTap: onTap,
        );
      },
    );
  }
}

class BranchFilterField extends StatelessWidget {
  final VoidCallback onTap;
  final IconData trailingIcon;

  const BranchFilterField({
    super.key,
    required this.onTap,
    this.trailingIcon = Icons.search,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesBloc, BranchesState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedBranch != null) {
          displayValue = _isArabic(context)
              ? state.selectedBranch!.braName
              : state.selectedBranch!.braEName;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "branch".tr(),
          value: displayValue,
          placeholder: "select_branch".tr(),
          trailingIcon: trailingIcon,
          onTap: onTap,
        );
      },
    );
  }
}
