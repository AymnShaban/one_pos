part of '../../live_sales_report_imports.dart';

class _BranchesCard extends StatelessWidget {
  final bool enabled;
  final String? disabledHint;
  final Set<int> selectedIds;
  final bool Function(List<BranchModel>) isAllSelected;
  final void Function(List<BranchModel>) onSelectAll;
  final void Function(int) onToggle;

  const _BranchesCard({
    this.enabled = true,
    this.disabledHint,
    required this.selectedIds,
    required this.isAllSelected,
    required this.onSelectAll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return _SectionCard(
      title: 'live_sales_report.branches'.tr(),
      child: _DisableWrap(
        enabled: enabled,
        hint: disabledHint,
        child: BlocBuilder<BranchBloc, BaseState<BranchModel>>(
          builder: (context, state) => _SelectableList<BranchModel>(
            state: state,
            isAllSelected: isAllSelected,
            onSelectAll: onSelectAll,
            isSelected: (b) => selectedIds.contains(b.branchId),
            labelOf: (b) => isAr ? b.branchArName : b.branchEnName,
            onToggle: (b) => onToggle(b.branchId),
          ),
        ),
      ),
    );
  }
}

class _DelegatesCard extends StatelessWidget {
  final bool enabled;
  final String? disabledHint;
  final Set<int> selectedIds;
  final bool Function(List<DelegateModel>) isAllSelected;
  final void Function(List<DelegateModel>) onSelectAll;
  final void Function(int) onToggle;

  const _DelegatesCard({
    this.enabled = true,
    this.disabledHint,
    required this.selectedIds,
    required this.isAllSelected,
    required this.onSelectAll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'live_sales_report.show_by_seller'.tr(),
      child: _DisableWrap(
        enabled: enabled,
        hint: disabledHint,
        child: BlocBuilder<DelegateBloc, BaseState<DelegateModel>>(
          builder: (context, state) => _SelectableList<DelegateModel>(
            state: state,
            isAllSelected: isAllSelected,
            onSelectAll: onSelectAll,
            isSelected: (d) => selectedIds.contains(d.empId),
            labelOf: (d) => d.empName,
            onToggle: (d) => onToggle(d.empId),
          ),
        ),
      ),
    );
  }
}

class _SelectableList<T> extends StatelessWidget {
  final BaseState<T> state;
  final bool Function(List<T>) isAllSelected;
  final void Function(List<T>) onSelectAll;
  final bool Function(T) isSelected;
  final String Function(T) labelOf;
  final void Function(T) onToggle;

  const _SelectableList({
    required this.state,
    required this.isAllSelected,
    required this.onSelectAll,
    required this.isSelected,
    required this.labelOf,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == Status.loading) {
      return AppLoadingView(
        size: 28,
        padding: EdgeInsets.symmetric(vertical: 12.h),
      );
    }
    if (state.status == Status.failure) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: AppErrorField(
          message: state.errorMessage ?? 'common.error'.tr(),
        ),
      );
    }
    final all = state.items;
    return Column(
      children: [
        _CheckRow(
          label: 'live_sales_report.all'.tr(),
          value: isAllSelected(all),
          onChanged: (v) => onSelectAll(v == true ? all : const []),
        ),
        for (final item in all)
          _CheckRow(
            label: labelOf(item),
            value: isSelected(item),
            onChanged: (_) => onToggle(item),
          ),
      ],
    );
  }
}
