import 'package:easy_localization/easy_localization.dart';

import '../../branches/branches_import.dart';
import 'report_multi_select_field.dart';

class ReportBranchFilter extends StatelessWidget {
  const ReportBranchFilter({
    super.key,
    this.enabled = true,
    this.collapsible = false,
    this.twoColumnThreshold = 4,
  });

  final bool enabled;
  final bool collapsible;
  final int? twoColumnThreshold;

  static String branchLabel(BranchModel branch, bool isArabic) {
    if (isArabic || branch.braEName.trim().isEmpty) return branch.braName;
    return branch.braEName;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    return BlocBuilder<BranchesBloc, BranchesState>(
      builder: (context, state) {
        final bloc = context.read<BranchesBloc>();
        void select(Set<int> ids) =>
            bloc.add(UpdateBranchesSelection(branchIds: ids));
        return ReportMultiSelectField<BranchModel, int>(
          title: 'branches'.tr(),
          items: state.branches,
          idOf: (b) => b.id,
          labelOf: (b) => branchLabel(b, isArabic),
          selectedIds: state.selectedBranchIds,
          enabled: enabled,
          collapsible: collapsible,
          twoColumnThreshold: twoColumnThreshold,
          isLoading: state.status == Status.loading,
          loadingMessage: 'loading_branches'.tr(),
          errorMessage: state.status == Status.failure
              ? (state.errorMessage ?? 'error_loading_branches'.tr())
              : null,
          onRetry: () => bloc.add(const LoadBranches()),
          onToggle: (b) =>
              select(Set<int>.from(state.selectedBranchIds)..toggle(b.id)),
          onSelectAll: () => select(state.branches.map((b) => b.id).toSet()),
          onClear: () => select(<int>{}),
        );
      },
    );
  }
}

extension on Set<int> {
  void toggle(int id) {
    if (!remove(id)) add(id);
  }
}
