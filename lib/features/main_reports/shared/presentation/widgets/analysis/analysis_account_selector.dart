import 'package:flutter/material.dart';

import '../../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../data/models/report_account.dart';
import 'analysis_account_field.dart';

class AnalysisAccountSelector extends StatelessWidget {
  final Status status;
  final String? errorMessage;
  final List<ReportAccount> accounts;
  final int? selectedAccountId;
  final VoidCallback onRetry;
  final ValueChanged<int> onAccountSelected;
  final VoidCallback onClear;

  const AnalysisAccountSelector({
    super.key,
    required this.status,
    required this.errorMessage,
    required this.accounts,
    required this.selectedAccountId,
    required this.onRetry,
    required this.onAccountSelected,
    required this.onClear,
  });

  ReportAccount? _byId(int? id) {
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  int _idByName(String name) {
    for (final account in accounts) {
      if (account.name == name) return account.id;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _byId(selectedAccountId);
    return AnalysisAccountField(
      status: status,
      errorMessage: errorMessage,
      onRetry: onRetry,
      accountNames: accounts.map((e) => e.name).toList(),
      selectedAccountName: selected != null && selected.id != 0
          ? selected.name
          : null,
      isSelected: selectedAccountId != null,
      onAccountNameSelected: (name) => onAccountSelected(_idByName(name)),
      onClear: onClear,
    );
  }
}
