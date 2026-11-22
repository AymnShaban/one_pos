import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../branch_profit_import.dart';
import 'branch_checkbox_tile.dart';
import 'branch_expand_toggle.dart';
import 'branch_select_all_button.dart';

class BranchSelectionSection extends StatefulWidget {
  const BranchSelectionSection({super.key});

  @override
  State<BranchSelectionSection> createState() => _BranchSelectionSectionState();
}

class _BranchSelectionSectionState extends State<BranchSelectionSection> {
  bool _isExpanded = true;

  void _toggleExpanded() => setState(() => _isExpanded = !_isExpanded);

  void _updateSelection(Set<int> ids) {
    context.read<BranchesBloc>().add(UpdateBranchesSelection(branchIds: ids));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesBloc, BranchesState>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return AppLoadingField(message: 'loading_branches'.tr());
        }
        if (state.status == Status.failure) {
          return AppErrorField(
            message: state.errorMessage ?? 'error_loading_branches'.tr(),
            onRetry: () => context.read<BranchesBloc>().add(LoadBranches()),
          );
        }
        return _buildBranchesList(context, state);
      },
    );
  }

  Widget _buildBranchesList(BuildContext context, BranchesState state) {
    final branches = state.branches;
    final selectedIds = state.selectedBranchIds;
    final isRTL = context.locale.languageCode == 'ar';
    final allSelected = branches.isNotEmpty &&
        branches.every((branch) => selectedIds.contains(branch.id));

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'branches'.tr(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              if (branches.isNotEmpty)
                BranchSelectAllButton(
                  allSelected: allSelected,
                  onTap: () => _updateSelection(
                    allSelected ? <int>{} : branches.map((b) => b.id).toSet(),
                  ),
                ),
              SizedBox(width: 8.w),
              BranchExpandToggle(
                isExpanded: _isExpanded,
                onTap: _toggleExpanded,
              ),
            ],
          ),
          if (_isExpanded)
            Column(
              children: [
                for (final branch in branches)
                  BranchCheckboxTile(
                    displayName: isRTL
                        ? (branch.braName ?? branch.braEName ?? '')
                        : (branch.braEName ?? branch.braName ?? ''),
                    isSelected: selectedIds.contains(branch.id),
                    onChanged: (value) {
                      final newSelection = Set<int>.from(selectedIds);
                      if (value == true) {
                        newSelection.add(branch.id);
                      } else {
                        newSelection.remove(branch.id);
                      }
                      _updateSelection(newSelection);
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
