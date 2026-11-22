import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../../../../core/widgets/filter_field.dart';
import '../../../../../../../core/widgets/state_views/state_views.dart';
import 'analysis_filter_section.dart';

class AnalysisAccountField extends StatelessWidget {
  final Status status;
  final String? errorMessage;
  final VoidCallback onRetry;
  final List<String> accountNames;
  final String? selectedAccountName;
  final bool isSelected;
  final ValueChanged<String> onAccountNameSelected;
  final VoidCallback onClear;

  const AnalysisAccountField({
    super.key,
    required this.status,
    required this.errorMessage,
    required this.onRetry,
    required this.accountNames,
    required this.selectedAccountName,
    required this.isSelected,
    required this.onAccountNameSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (status == Status.loading) {
      return const AppLoadingField();
    }
    if (status == Status.failure) {
      return AppErrorField(
        message: errorMessage ?? 'error_loading_accounts'.tr(),
        onRetry: onRetry,
      );
    }
    return AnalysisFilterSection(
      title: 'select_account'.tr(),
      child: FilterField(
        label: 'account'.tr(),
        value: selectedAccountName,
        placeholder: 'select_account'.tr(),
        isSelected: isSelected,
        icon: Icons.account_balance,
        options: accountNames,
        enableSearch: true,
        searchHint: 'search_accounts'.tr(),
        onChanged: (value) {
          if (value != null) onAccountNameSelected(value);
        },
        onClear: onClear,
      ),
    );
  }
}
