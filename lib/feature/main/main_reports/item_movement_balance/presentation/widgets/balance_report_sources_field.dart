import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';

import '../../item_movement_balance_import.dart';
import 'balance_source_chips.dart';

class BalanceReportSourcesField extends StatefulWidget {
  const BalanceReportSourcesField({
    super.key,
    required this.selectedSources,
    required this.onChanged,
  });

  final List<MaterialGroupMotionReportSourceModel> selectedSources;
  final ValueChanged<List<MaterialGroupMotionReportSourceModel>> onChanged;

  @override
  State<BalanceReportSourcesField> createState() =>
      _BalanceReportSourcesFieldState();
}

class _BalanceReportSourcesFieldState extends State<BalanceReportSourcesField> {
  bool _isExpanded = false;

  void _selectByNames(
    List<MaterialGroupMotionReportSourceModel> sources,
    Set<String> names,
  ) {
    widget.onChanged(sources.where((e) => names.contains(e.name)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MaterialGroupMotionReportSourceBloc,
        MaterialGroupMotionReportSourceState>(
      builder: (context, state) {
        if (state.status == Status.loading) return const AppLoadingField();
        if (state.status == Status.failure) {
          return AppErrorField(
            message: state.errorMessage ?? 'error_loading_report_sources'.tr(),
            onRetry: () => context
                .read<MaterialGroupMotionReportSourceBloc>()
                .add(const LoadMaterialGroupMotionReportSources()),
          );
        }
        return _buildContent(state.items);
      },
    );
  }

  Widget _buildContent(List<MaterialGroupMotionReportSourceModel> sources) {
    final selected = widget.selectedSources;
    final selectedNames = selected.map((e) => e.name).toSet();
    final isAllSelected =
        sources.isNotEmpty && selected.length == sources.length;
    final isPartiallySelected = selected.isNotEmpty && !isAllSelected;

    void toggleAll() => _selectByNames(
          sources,
          isAllSelected ? <String>{} : sources.map((e) => e.name).toSet(),
        );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: sources.isEmpty ? null : toggleAll,
                  child: Row(
                    children: [
                      Checkbox(
                        value: isPartiallySelected ? null : isAllSelected,
                        tristate: true,
                        onChanged:
                            sources.isEmpty ? null : (_) => toggleAll(),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'select_all'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                icon: AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textMuted,
                    size: 24.sp,
                  ),
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
              ),
              if (selected.isNotEmpty)
                IconButton(
                  onPressed: () => widget.onChanged([]),
                  icon: Icon(
                    Icons.close,
                    color: AppColors.textMuted,
                    size: 20.sp,
                  ),
                  padding: EdgeInsets.zero,
                  constraints:
                      BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: !_isExpanded
                ? const SizedBox.shrink()
                : BalanceSourceChips(
                    names: sources.map((e) => e.name).toList(growable: false),
                    selectedNames: selectedNames,
                    placeholder: 'select_sources'.tr(),
                    onToggle: (name, isSelected) {
                      final updated = Set<String>.from(selectedNames);
                      isSelected ? updated.remove(name) : updated.add(name);
                      _selectByNames(sources, updated);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
