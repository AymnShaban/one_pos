import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';

import '../../items_movement_import.dart';
import 'mti_source_checkbox_list.dart';

class MTIReportSourcesField extends StatefulWidget {
  const MTIReportSourcesField({
    super.key,
    required this.selectedSources,
    required this.onChanged,
  });

  final List<MTIReportSourceModel> selectedSources;
  final ValueChanged<List<MTIReportSourceModel>> onChanged;

  @override
  State<MTIReportSourcesField> createState() => _MTIReportSourcesFieldState();
}

class _MTIReportSourcesFieldState extends State<MTIReportSourcesField> {
  bool _isExpanded = false;

  void _toggleSource(MTIReportSourceModel source, bool isSelected) {
    final updated = List<MTIReportSourceModel>.from(widget.selectedSources);
    if (isSelected) {
      updated.removeWhere((e) => e.name == source.name);
    } else {
      updated.add(source);
    }
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MTIReportSourceBloc, MTIReportSourceState>(
      builder: (context, state) {
        if (state.status == Status.loading) return const AppLoadingField();
        if (state.status == Status.failure) {
          return AppErrorField(
            message: state.errorMessage ?? 'error_loading_report_sources'.tr(),
            onRetry: () =>
                context.read<MTIReportSourceBloc>().add(LoadMTIReportSources()),
          );
        }
        return _buildContent(state.items);
      },
    );
  }

  Widget _buildContent(List<MTIReportSourceModel> sources) {
    final selected = widget.selectedSources;
    final selectedNames = selected.map((e) => e.name).toSet();
    final isAllSelected =
        sources.isNotEmpty && selected.length == sources.length;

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
              Icon(Icons.source, color: AppColors.blue, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  selected.isEmpty
                      ? 'select_sources'.tr()
                      : '${selected.length} ${'selected'.tr()}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: selected.isEmpty
                        ? AppColors.textMuted
                        : AppColors.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: () => widget.onChanged(
                  isAllSelected ? [] : List.from(sources),
                ),
                child: Row(
                  children: [
                    Icon(
                      isAllSelected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: AppColors.blue,
                      size: 20.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'select_all'.tr(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textMuted,
                  size: 24.sp,
                ),
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 28.w, minHeight: 28.h),
              ),
              if (selected.isNotEmpty)
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: AppColors.textMuted,
                    size: 18.sp,
                  ),
                  onPressed: () => widget.onChanged([]),
                  padding: EdgeInsets.zero,
                  constraints:
                      BoxConstraints(minWidth: 28.w, minHeight: 28.h),
                ),
            ],
          ),
          if (_isExpanded && sources.isNotEmpty) ...[
            SizedBox(height: 12.h),
            MTISourceCheckboxList(
              sources: sources,
              selectedNames: selectedNames,
              onToggle: _toggleSource,
            ),
          ],
        ],
      ),
    );
  }
}
