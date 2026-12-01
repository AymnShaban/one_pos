import 'package:easy_localization/easy_localization.dart';

import '../../../main_reports/branch_profit_report/branch_profit_import.dart';
import '../../entries_imports.dart';
import 'voucher_form_elements.dart';
import 'voucher_selector_field.dart';

class VoucherBranchField extends StatelessWidget {
  const VoucherBranchField({
    super.key,
    required this.onSelected,
    required this.onCleared,
  });

  final ValueChanged<BranchModel> onSelected;
  final VoidCallback onCleared;

  static String _branchLabel(BranchModel branch) =>
      '${branch.braCode} - ${branch.braName}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesBloc, BranchesState>(
      builder: (context, state) {
        final selectedBranch = state.selectedBranch;
        final branchMap = {
          for (final branch in state.branches) _branchLabel(branch): branch,
        };
        return VoucherSelectorField(
          label: 'branch'.tr(),
          isLoading: state.status == Status.loading,
          emptyMessage: 'no_branches_available'.tr(),
          value: selectedBranch != null ? _branchLabel(selectedBranch) : null,
          placeholder: 'select_branch'.tr(),
          isSelected: selectedBranch != null,
          icon: Icons.business,
          options: branchMap.keys.toList(),
          searchHint: 'search_branch'.tr(),
          onChanged: (selectedName) {
            final branch = branchMap[selectedName];
            if (branch == null) return;
            context.read<BranchesBloc>().add(
              UpdateBranchesSelection.single(branch.id),
            );
            onSelected(branch);
          },
          onClear: () {
            context.read<BranchesBloc>().add(UpdateBranchesSelection.clear());
            onCleared();
          },
        );
      },
    );
  }
}

class VoucherCurrencyField extends StatelessWidget {
  const VoucherCurrencyField({
    super.key,
    required this.showValidation,
    required this.onSelected,
  });

  final bool showValidation;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrenciesBloc, CurrenciesState>(
      builder: (context, state) {
        final selectedCurrency = state.selectedCurrency;
        final currencyMap = {
          for (final currency in state.currencies)
            currency.currencyName: currency,
        };
        return VoucherSelectorField(
          label: 'currency'.tr(),
          isRequired: true,
          isLoading: state.status == Status.loading,
          emptyMessage: 'no_currencies_available'.tr(),
          boxedEmptyMessage: true,
          value: selectedCurrency?.currencyName,
          placeholder: 'select_currency'.tr(),
          isSelected: selectedCurrency != null,
          icon: Icons.currency_exchange,
          options: currencyMap.keys.toList(),
          searchHint: 'search_currency'.tr(),
          onChanged: (selectedName) {
            final currency = currencyMap[selectedName];
            if (currency == null) return;
            context.read<CurrenciesBloc>().add(
              SelectCurrency(
                currencyId: currency.currencyID,
                exchangeRate: currency.rate,
              ),
            );
            onSelected();
          },
          onClear: () {},
          validationMessage: showValidation && selectedCurrency == null
              ? 'please_select_currency'.tr()
              : null,
        );
      },
    );
  }
}

class VoucherExchangeRateField extends StatelessWidget {
  const VoucherExchangeRateField({super.key});

  @override
  Widget build(BuildContext context) {
    return VoucherLabeledField(
      label: 'exchange_rate'.tr(),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: VoucherFieldStyles.field(),
        child: Row(
          children: [
            Icon(Icons.currency_exchange, size: 18.sp, color: AppColors.brand),
            SizedBox(width: 8.w),
            BlocSelector<CurrenciesBloc, CurrenciesState, double>(
              selector: (state) => state.selectedExchangeRate ?? 1.0,
              builder: (context, exchangeRate) => Text(
                exchangeRate.toStringAsFixed(3),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
