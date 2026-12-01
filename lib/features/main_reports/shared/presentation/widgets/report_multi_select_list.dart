import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';

import 'report_checkbox_tile.dart';

class ReportMultiSelectList<T, K> extends StatelessWidget {
  const ReportMultiSelectList({
    super.key,
    required this.items,
    required this.idOf,
    required this.labelOf,
    required this.selectedIds,
    required this.onToggle,
    this.onSelectAll,
    this.onClear,
    this.allLabel,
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
  final VoidCallback? onSelectAll;
  final VoidCallback? onClear;
  final String? allLabel;
  final bool isLoading;
  final String? loadingMessage;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyMessage;
  final bool enabled;
  final String? disabledHint;
  final int? twoColumnThreshold;

  static bool allSelectedOf<T, K>(
    List<T> items,
    Set<K> selectedIds,
    K Function(T) idOf,
  ) => items.isNotEmpty && items.every((e) => selectedIds.contains(idOf(e)));

  bool get _allSelected => allSelectedOf(items, selectedIds, idOf);

  void _onAllTap() {
    if (_allSelected) {
      onClear?.call();
    } else {
      onSelectAll?.call();
    }
  }

  Widget _tile(T item) {
    return ReportCheckboxTile(
      label: labelOf(item),
      isSelected: selectedIds.contains(idOf(item)),
      onTap: () => onToggle(item),
    );
  }

  Widget _items() {
    final threshold = twoColumnThreshold;
    if (threshold == null || items.length <= threshold) {
      return Column(children: items.map(_tile).toList());
    }
    final half = (items.length / 2).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: items.take(half).map(_tile).toList())),
        SizedBox(width: 12.w),
        Expanded(child: Column(children: items.skip(half).map(_tile).toList())),
      ],
    );
  }

  Widget _content() {
    if (isLoading) return AppLoadingField(message: loadingMessage);
    if (errorMessage != null) {
      return AppErrorField(message: errorMessage!, onRetry: onRetry);
    }
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Text(
          emptyMessage ?? 'no_data_found'.tr(),
          style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
        ),
      );
    }
    final hasAllTile = allLabel != null && onSelectAll != null;
    final someSelected = items.any((e) => selectedIds.contains(idOf(e)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasAllTile)
          ReportCheckboxTile(
            label: allLabel!,
            isSelected: _allSelected,
            isPartial: someSelected && !_allSelected,
            emphasized: true,
            onTap: _onAllTap,
          ),
        _items(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _content();
    if (enabled) return content;
    final hint = disabledHint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint != null && hint.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: 6.h),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 14.sp,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    hint,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Opacity(opacity: 0.45, child: IgnorePointer(child: content)),
      ],
    );
  }
}
