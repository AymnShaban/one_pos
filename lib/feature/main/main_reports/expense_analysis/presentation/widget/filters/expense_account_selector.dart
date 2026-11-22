import '../../../expense_analysis_imports.dart';

class ExpenseAccountSelector extends StatelessWidget {
  final int? selectedAccountId;
  final VoidCallback onRetry;
  final ValueChanged<int> onAccountSelected;
  final VoidCallback onClear;

  const ExpenseAccountSelector({
    super.key,
    required this.selectedAccountId,
    required this.onRetry,
    required this.onAccountSelected,
    required this.onClear,
  });

  static ExpenseAccountModel _emptyAccount() =>
      ExpenseAccountModel(id: 0, name: '', code: '');

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseAccountsBloc, ExpenseAccountsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.accounts != current.accounts ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        final accounts = state.accounts;
        final selectedAccount = accounts.firstWhere(
          (account) => account.id == selectedAccountId,
          orElse: _emptyAccount,
        );
        return AnalysisAccountField(
          status: state.status,
          errorMessage: state.errorMessage,
          onRetry: onRetry,
          accountNames: accounts.map((e) => e.name).toList(),
          selectedAccountName:
              selectedAccount.id != 0 ? selectedAccount.name : null,
          isSelected: selectedAccountId != null,
          onAccountNameSelected: (name) => onAccountSelected(
            accounts
                .firstWhere(
                  (account) => account.name == name,
                  orElse: _emptyAccount,
                )
                .id,
          ),
          onClear: onClear,
        );
      },
    );
  }
}
