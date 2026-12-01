import 'package:easy_localization/easy_localization.dart';

import '../../entries_imports.dart';
import 'voucher_selector_field.dart';

String _accountOptionLabel(AccountModel account) =>
    '${account.acCode ?? ''} - ${account.acName ?? ''}';

Map<String, AccountModel> _accountOptions(List<AccountModel>? accounts) {
  return {
    for (final account in accounts ?? const <AccountModel>[])
      _accountOptionLabel(account): account,
  };
}

bool _statusChanged(
  BaseState<List<AccountModel>> prev,
  BaseState<List<AccountModel>> curr,
) => prev.status != curr.status || prev.data != curr.data;

class VoucherPersonAccountField extends StatelessWidget {
  const VoucherPersonAccountField({
    super.key,
    required this.selectedAccount,
    required this.showValidation,
    required this.onSelected,
    required this.onCleared,
  });

  final AccountModel? selectedAccount;
  final bool showValidation;
  final ValueChanged<AccountModel?> onSelected;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainAccountsBloc, BaseState<List<AccountModel>>>(
      buildWhen: _statusChanged,
      builder: (context, state) {
        final accountMap = _accountOptions(state.data);
        final selected = selectedAccount;
        return VoucherSelectorField(
          label: 'person_account'.tr(),
          isRequired: true,
          isLoading: state.status == Status.loading,
          emptyMessage: 'no_person_accounts_available'.tr(),
          value: selected != null
              ? '${selected.acName ?? ''} - ${selected.acCode ?? ''}'
              : null,
          placeholder: 'select_person_account'.tr(),
          isSelected: selected != null,
          icon: Icons.person,
          options: accountMap.keys.toList(),
          searchHint: 'search_person_account'.tr(),
          onChanged: (selectedName) {
            if (selectedName != null && accountMap.containsKey(selectedName)) {
              onSelected(accountMap[selectedName]);
            }
          },
          onClear: onCleared,
          validationMessage: showValidation && selected == null
              ? 'please_select_person_account'.tr()
              : null,
        );
      },
    );
  }
}

class VoucherMainAccountField extends StatelessWidget {
  const VoucherMainAccountField({
    super.key,
    required this.selectedAccount,
    required this.showValidation,
    required this.onSelected,
    required this.onCleared,
  });

  final AccountModel? selectedAccount;
  final bool showValidation;
  final ValueChanged<AccountModel?> onSelected;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FillAccountsBloc, BaseState<List<AccountModel>>>(
      buildWhen: _statusChanged,
      builder: (context, state) {
        final accountMap = _accountOptions(state.data);
        final selected = selectedAccount;
        return VoucherSelectorField(
          label: 'main_account'.tr(),
          isRequired: true,
          isLoading: state.status == Status.loading,
          emptyMessage: 'no_main_accounts_available'.tr(),
          value: selected != null ? _accountOptionLabel(selected) : null,
          placeholder: 'select_main_account'.tr(),
          isSelected: selected != null,
          icon: Icons.account_balance,
          options: accountMap.keys.toList(),
          searchHint: 'search_main_account'.tr(),
          onChanged: (selectedName) {
            if (selectedName != null && accountMap.containsKey(selectedName)) {
              onSelected(accountMap[selectedName]);
            }
          },
          onClear: onCleared,
          validationMessage: showValidation && selected == null
              ? 'please_select_main_account'.tr()
              : null,
        );
      },
    );
  }
}
