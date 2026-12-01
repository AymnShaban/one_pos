import 'package:easy_localization/easy_localization.dart';

import '../../item_movement_balance_import.dart';

class BalanceReportSourcesField extends StatelessWidget {
  const BalanceReportSourcesField({
    super.key,
    required this.selectedSources,
    required this.onChanged,
  });

  final List<MaterialGroupMotionReportSourceModel> selectedSources;
  final ValueChanged<List<MaterialGroupMotionReportSourceModel>> onChanged;

  void _selectByNames(
    List<MaterialGroupMotionReportSourceModel> sources,
    Set<String> names,
  ) {
    onChanged(sources.where((e) => names.contains(e.name)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      MaterialGroupMotionReportSourceBloc,
      MaterialGroupMotionReportSourceState
    >(
      builder: (context, state) {
        final sources = state.items;
        final selectedNames = selectedSources.map((e) => e.name).toSet();
        return ReportMultiSelectField<
          MaterialGroupMotionReportSourceModel,
          String
        >(
          icon: Icons.source,
          placeholder: 'select_sources'.tr(),
          collapsible: true,
          initiallyExpanded: false,
          showClearButton: true,
          twoColumnThreshold: 10,
          items: sources,
          idOf: (e) => e.name,
          labelOf: (e) => e.name,
          selectedIds: selectedNames,
          isLoading: state.status == Status.loading,
          errorMessage: state.status == Status.failure
              ? (state.errorMessage ?? 'error_loading_report_sources'.tr())
              : null,
          onRetry: () => context
              .read<MaterialGroupMotionReportSourceBloc>()
              .add(const LoadMaterialGroupMotionReportSources()),
          onToggle: (source) {
            final updated = Set<String>.from(selectedNames);
            if (!updated.remove(source.name)) updated.add(source.name);
            _selectByNames(sources, updated);
          },
          onSelectAll: () =>
              _selectByNames(sources, sources.map((e) => e.name).toSet()),
          onDeselectAll: () => _selectByNames(sources, <String>{}),
          onClear: () => onChanged([]),
        );
      },
    );
  }
}
