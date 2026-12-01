import '../../revenue_analysis_import.dart';

class RevenueAccountSelector extends StatelessWidget {
  final int? selectedAccountId;
  final VoidCallback onRetry;
  final ValueChanged<int> onAccountSelected;
  final VoidCallback onClear;

  const RevenueAccountSelector({
    super.key,
    required this.selectedAccountId,
    required this.onRetry,
    required this.onAccountSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RevenueAccountsBloc, RevenueAccountsState>(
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
