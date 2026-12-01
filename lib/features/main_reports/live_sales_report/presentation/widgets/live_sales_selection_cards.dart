part of '../../live_sales_report_imports.dart';

class _BranchesCard extends StatelessWidget {
  final bool enabled;
  final String? disabledHint;
  final Set<int> selectedIds;
  final void Function(List<BranchModel>) onSelectAll;
  final void Function(int) onToggle;

  const _BranchesCard({
    this.enabled = true,
    this.disabledHint,
    required this.selectedIds,
    required this.onSelectAll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return _SectionCard(
      title: 'live_sales_report.branches'.tr(),
      child: BlocBuilder<SalesBranchBloc, BaseState<BranchModel>>(
        builder: (context, state) => _SelectionList<BranchModel>(
          state: state,
          enabled: enabled,
          disabledHint: disabledHint,
          selectedIds: selectedIds,
          idOf: (b) => b.branchId,
          labelOf: (b) => isAr ? b.branchArName : b.branchEnName,
          onSelectAll: onSelectAll,
          onToggle: onToggle,
        ),
      ),
    );
  }
}

class _DelegatesCard extends StatelessWidget {
  final bool enabled;
  final String? disabledHint;
  final Set<int> selectedIds;
  final void Function(List<DelegateModel>) onSelectAll;
  final void Function(int) onToggle;

  const _DelegatesCard({
    this.enabled = true,
    this.disabledHint,
    required this.selectedIds,
    required this.onSelectAll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'live_sales_report.show_by_seller'.tr(),
      child: BlocBuilder<DelegateBloc, BaseState<DelegateModel>>(
        builder: (context, state) => _SelectionList<DelegateModel>(
          state: state,
          enabled: enabled,
          disabledHint: disabledHint,
          selectedIds: selectedIds,
          idOf: (d) => d.empId,
          labelOf: (d) => d.empName,
          onSelectAll: onSelectAll,
          onToggle: onToggle,
        ),
      ),
    );
  }
}

class _SelectionList<T> extends StatelessWidget {
  final BaseState<T> state;
  final bool enabled;
  final String? disabledHint;
  final Set<int> selectedIds;
  final int Function(T) idOf;
  final String Function(T) labelOf;
  final void Function(List<T>) onSelectAll;
  final void Function(int) onToggle;

  const _SelectionList({
    required this.state,
    required this.enabled,
    required this.disabledHint,
    required this.selectedIds,
    required this.idOf,
    required this.labelOf,
    required this.onSelectAll,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final items = state.items;
    return ReportMultiSelectList<T, int>(
      items: items,
      idOf: idOf,
      labelOf: labelOf,
      selectedIds: selectedIds,
      allLabel: 'live_sales_report.all'.tr(),
      onSelectAll: () => onSelectAll(items),
      onClear: () => onSelectAll(const []),
      onToggle: (item) => onToggle(idOf(item)),
      isLoading: state.status == Status.loading,
      errorMessage: state.status == Status.failure
          ? (state.errorMessage ?? 'common.error'.tr())
          : null,
      enabled: enabled,
      disabledHint: disabledHint,
    );
  }
}
