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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseAccountsBloc, ExpenseAccountsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.accounts != current.accounts ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) => AnalysisAccountSelector(
        status: state.status,
        errorMessage: state.errorMessage,
        accounts: state.accounts,
        selectedAccountId: selectedAccountId,
        onRetry: onRetry,
        onAccountSelected: onAccountSelected,
        onClear: onClear,
      ),
    );
  }
}
