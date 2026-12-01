import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

import 'report_multi_select_list.dart';
import 'report_select_all_button.dart';

class ReportMultiSelectField<T, K> extends StatefulWidget {
  const ReportMultiSelectField({
    super.key,
    required this.items,
    required this.idOf,
    required this.labelOf,
    required this.selectedIds,
    required this.onToggle,
    this.title,
    this.icon,
    this.placeholder,
    this.onSelectAll,
    this.onDeselectAll,
    this.onClear,
    this.showClearButton = false,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.isLoading = false,
    this.loadingMessage,
    this.errorMessage,
    this.onRetry,
    this.emptyMessage,
    this.enabled = true,
    this.disabledHint,
    this.twoColumnThreshold,
  });

  final List<T> items;
  final K Function(T item) idOf;
  final String Function(T item) labelOf;
  final Set<K> selectedIds;
  final ValueChanged<T> onToggle;
  final String? title;
  final IconData? icon;
  final String? placeholder;
  final VoidCallback? onSelectAll;
  final VoidCallback? onDeselectAll;
  final VoidCallback? onClear;
  final bool showClearButton;
  final bool collapsible;
  final bool initiallyExpanded;
  final bool isLoading;
  final String? loadingMessage;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyMessage;
  final bool enabled;
  final String? disabledHint;
  final int? twoColumnThreshold;

  @override
  State<ReportMultiSelectField<T, K>> createState() =>
      _ReportMultiSelectFieldState<T, K>();
}

class _ReportMultiSelectFieldState<T, K>
    extends State<ReportMultiSelectField<T, K>> {
  late bool _expanded = widget.initiallyExpanded;

  int get _selectedCount => widget.items
      .where((e) => widget.selectedIds.contains(widget.idOf(e)))
      .length;

  String get _summary {
    final total = widget.items.length;
    final count = _selectedCount;
    if (count == 0) return widget.placeholder ?? '0 / $total';
    return '$count / $total ${'selected'.tr()}';
  }

  bool get _showBody =>
      !widget.collapsible ||
      _expanded ||
      widget.isLoading ||
      widget.errorMessage != null;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final allSelected = ReportMultiSelectList.allSelectedOf(
      w.items,
      w.selectedIds,
      w.idOf,
    );
    final canAct = w.enabled && !w.isLoading && w.items.isNotEmpty;
    final iconConstraints = BoxConstraints(minWidth: 28.w, minHeight: 28.w);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (w.icon != null) ...[
                Icon(w.icon, color: AppColors.blue, size: 18.sp),
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: _Heading(title: w.title, summary: _summary),
              ),
              if (w.onSelectAll != null && w.items.isNotEmpty) ...[
                SizedBox(width: 6.w),
                ReportSelectAllButton(
                  allSelected: allSelected,
                  onTap: !canAct
                      ? null
                      : (allSelected
                            ? (w.onDeselectAll ?? w.onClear)
                            : w.onSelectAll),
                ),
              ],
              if (w.showClearButton && w.onClear != null && _selectedCount > 0)
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: AppColors.textMuted,
                    size: 18.sp,
                  ),
                  onPressed: canAct ? w.onClear : null,
                  padding: EdgeInsets.zero,
                  constraints: iconConstraints,
                ),
              if (w.collapsible)
                IconButton(
                  icon: Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textMuted,
                    size: 22.sp,
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  padding: EdgeInsets.zero,
                  constraints: iconConstraints,
                ),
            ],
          ),
          if (_showBody) ...[
            SizedBox(height: 6.h),
            ReportMultiSelectList<T, K>(
              items: w.items,
              idOf: w.idOf,
              labelOf: w.labelOf,
              selectedIds: w.selectedIds,
              onToggle: w.onToggle,
              isLoading: w.isLoading,
              loadingMessage: w.loadingMessage,
              errorMessage: w.errorMessage,
              onRetry: w.onRetry,
              emptyMessage: w.emptyMessage,
              enabled: w.enabled,
              disabledHint: w.disabledHint,
              twoColumnThreshold: w.twoColumnThreshold,
            ),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.summary});

  final String? title;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final summaryText = Text(
      summary,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: title == null ? 14.sp : 11.sp,
        color: title == null ? AppColors.textDark : AppColors.textMuted,
      ),
    );
    if (title == null) return summaryText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        summaryText,
      ],
    );
  }
}
