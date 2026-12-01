import 'package:easy_localization/easy_localization.dart';

import '../../items_movement_import.dart';

class MTIReportSourcesField extends StatelessWidget {
  const MTIReportSourcesField({
    super.key,
    required this.selectedSources,
    required this.onChanged,
  });

  final List<MTIReportSourceModel> selectedSources;
  final ValueChanged<List<MTIReportSourceModel>> onChanged;

  void _toggleSource(MTIReportSourceModel source) {
    final updated = List<MTIReportSourceModel>.from(selectedSources);
    final isSelected = updated.any((e) => e.name == source.name);
    if (isSelected) {
      updated.removeWhere((e) => e.name == source.name);
    } else {
      updated.add(source);
    }
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MTIReportSourceBloc, MTIReportSourceState>(
      builder: (context, state) {
        final sources = state.items;
        return ReportMultiSelectField<MTIReportSourceModel, String>(
          icon: Icons.source,
          placeholder: 'select_sources'.tr(),
          collapsible: true,
          initiallyExpanded: false,
          showClearButton: true,
          twoColumnThreshold: 10,
          items: sources,
          idOf: (e) => e.name,
          labelOf: (e) => e.name,
          selectedIds: selectedSources.map((e) => e.name).toSet(),
          isLoading: state.status == Status.loading,
          errorMessage: state.status == Status.failure
              ? (state.errorMessage ?? 'error_loading_report_sources'.tr())
              : null,
          onRetry: () => context.read<MTIReportSourceBloc>().add(
            const LoadMTIReportSources(),
          ),
          onToggle: _toggleSource,
          onSelectAll: () => onChanged(List.from(sources)),
          onClear: () => onChanged([]),
        );
      },
    );
  }
}
