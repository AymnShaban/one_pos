import 'package:easy_localization/easy_localization.dart';

import '../../../../core/widgets/filters/filter_field.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../customer_account_imports.dart';

class StatementMainAccountSelector extends StatelessWidget {
  const StatementMainAccountSelector({
    super.key,
    required this.selectedAccount,
    required this.onSelected,
    required this.onClear,
  });

  final MainAccountModel? selectedAccount;
  final ValueChanged<MainAccountModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainAccountsBloc, BaseState<List<MainAccountModel>>>(
      builder: (context, state) {
        if (state.status == Status.loading) return const AppLoadingField();
        if (state.status == Status.failure) {
          return AppErrorField(
            message: state.errorMessage ?? 'error_loading_accounts'.tr(),
            onRetry: () =>
                context.read<MainAccountsBloc>().add(const LoadMainAccounts()),
          );
        }
        final accounts = state.data ?? const <MainAccountModel>[];
        return FilterField(
          label: 'main_account'.tr(),
          value: selectedAccount?.displayName,
          placeholder: 'select_main_account'.tr(),
          isSelected: selectedAccount != null,
          icon: Icons.account_balance,
          options: accounts.map((e) => e.displayName).toList(),
          enableSearch: true,
          searchHint: 'search_accounts'.tr(),
          onChanged: (value) {
            if (value == null) return;
            onSelected(
              accounts.firstWhere(
                (account) => account.displayName == value,
                orElse: () => const MainAccountModel(),
              ),
            );
          },
          onClear: selectedAccount != null ? onClear : null,
        );
      },
    );
  }
}

class StatementCustomerRangeSelector extends StatelessWidget {
  const StatementCustomerRangeSelector({
    super.key,
    required this.fromCustomer,
    required this.toCustomer,
    required this.onFromSelected,
    required this.onToSelected,
    required this.onFromClear,
    required this.onToClear,
  });

  final CustomerSupplierModel? fromCustomer;
  final CustomerSupplierModel? toCustomer;
  final ValueChanged<CustomerSupplierModel> onFromSelected;
  final ValueChanged<CustomerSupplierModel> onToSelected;
  final VoidCallback onFromClear;
  final VoidCallback onToClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      CustomerSupplierBloc,
      BaseState<List<CustomerSupplierModel>>
    >(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return Row(
            children: [
              const Expanded(child: AppLoadingField()),
              SizedBox(width: 8.w),
              const Expanded(child: AppLoadingField()),
            ],
          );
        }
        if (state.status == Status.failure) {
          return AppErrorField(
            message: state.errorMessage ?? 'error_loading_customers'.tr(),
            onRetry: () => context.read<CustomerSupplierBloc>().add(
              const LoadCustomerSuppliers(),
            ),
          );
        }
        final customers = state.data ?? const <CustomerSupplierModel>[];
        final names = uniqueAccountNames(customers);
        return Row(
          children: [
            Expanded(
              child: _buildField(
                customers: customers,
                names: names,
                label: 'from_customer'.tr(),
                placeholder: 'select_from_customer'.tr(),
                icon: Icons.arrow_forward,
                selected: fromCustomer,
                onSelected: onFromSelected,
                onClear: onFromClear,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _buildField(
                customers: customers,
                names: names,
                label: 'to_customer'.tr(),
                placeholder: 'select_to_customer'.tr(),
                icon: Icons.arrow_back,
                selected: toCustomer,
                onSelected: onToSelected,
                onClear: onToClear,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildField({
    required List<CustomerSupplierModel> customers,
    required List<String> names,
    required String label,
    required String placeholder,
    required IconData icon,
    required CustomerSupplierModel? selected,
    required ValueChanged<CustomerSupplierModel> onSelected,
    required VoidCallback onClear,
  }) {
    return FilterField(
      label: label,
      value: selected?.displayName,
      placeholder: placeholder,
      isSelected: selected != null,
      icon: icon,
      isCompact: true,
      options: names,
      enableSearch: true,
      searchHint: 'search_customers'.tr(),
      onChanged: (value) {
        if (value == null) return;
        final index = names.indexOf(value);
        onSelected(
          index < 0 ? const CustomerSupplierModel() : customers[index],
        );
      },
      onClear: selected != null ? onClear : null,
    );
  }
}

List<String> uniqueAccountNames(List<CustomerSupplierModel> accounts) {
  final counts = <String, int>{};
  for (final a in accounts) {
    counts[a.displayName] = (counts[a.displayName] ?? 0) + 1;
  }
  final seen = <String>{};
  return [
    for (final a in accounts)
      (counts[a.displayName] ?? 0) > 1 && a.displayCode.isNotEmpty
          ? '${a.displayName} (${a.displayCode})'
          : a.displayName,
  ].map((n) => seen.add(n) ? n : '$n ·${seen.length}').toList();
}
