import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';
import '../../manager/receipt_designer_cubit.dart';
import '../element_ui.dart';
import 'columns_selector.dart';

/// Compact editor card for one layout [row].
///
/// Collapsed: one line per element — drag handle (reorders rows) | icon tile |
/// name | visibility eye | ⋮ menu. Tapping the card selects it (the cubit's
/// element selection); the selected card gets a primary border + tint and
/// expands to show the 1–4 [ColumnsSelector]. Tapping an already-selected
/// element opens its properties.
///
/// Multi-column rows list their elements grouped per column; each group is a
/// drop target and each element can be long-press-dragged between columns.
/// Every drag action also has a menu equivalent.
class RowEditorCard extends StatelessWidget {
  const RowEditorCard({
    super.key,
    required this.row,
    required this.index,
    required this.selectedId,
    required this.cubit,
    required this.onEdit,
  });

  final ReceiptRow row;
  final int index;
  final String? selectedId;

  /// The screen-owned cubit, injected directly so the card never does a provider
  /// lookup. ReorderableListView rebuilds the dragged row inside the root
  /// Overlay (above the screen's BlocProvider), where a `context.read` would
  /// throw ProviderNotFoundException; holding the instance avoids that entirely.
  final ReceiptDesignerCubit cubit;
  final void Function(ReceiptElement) onEdit;

  /// A row is selected when it holds the selected element.
  bool get isSelected =>
      selectedId != null && row.elements.any((e) => e.id == selectedId);

  bool get _multi => row.columns.length > 1;

  void _selectRow() {
    if (isSelected || row.elements.isEmpty) return;
    cubit.select(row.elements.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final selected = isSelected;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: _selectRow,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: selected ? AppColors.backgroundColor2 : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: selected ? AppColors.mainAppColor : AppColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          padding: EdgeInsetsDirectional.fromSTEB(4.w, 2.h, 4.w, 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._body(context),
              if (selected) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.line,
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    10.w,
                    10.h,
                    10.w,
                    10.h,
                  ),
                  child: ColumnsSelector(
                    count: row.columns.length,
                    onCount: (n) => cubit.setRowColumnCount(row.id, n),
                    onFlex: (f) => cubit.setRowColumnFlex(row.id, f),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    final out = <Widget>[];
    var first = true;
    for (var c = 0; c < row.columns.length; c++) {
      final col = row.columns[c];
      final lines = <Widget>[
        if (col.elements.isEmpty)
          _emptyColumnLine(first: first)
        else
          for (final el in col.elements) ...[
            _draggableLine(context, el, c, first: first),
          ],
      ];
      // only the very first line carries the drag handle
      first = false;
      out.add(
        DragTarget<String>(
          onWillAcceptWithDetails: (_) => true,
          onAcceptWithDetails: (d) => cubit.moveElement(d.data, row.id, c),
          builder: (ctx, candidate, _) => Container(
            decoration: candidate.isNotEmpty
                ? BoxDecoration(
                    color: AppColors.backgroundColor2,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: AppColors.mainAppColor),
                  )
                : null,
            child: Row(
              children: [
                if (_multi) _columnBadge(c),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: lines,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return out;
  }

  /// Leading slot: the row's drag handle on the first line, an equal-width
  /// spacer on the others so names stay aligned.
  Widget _leading({required bool first}) {
    final size = 30.w;
    if (!first) return SizedBox(width: size);
    return ReorderableDragStartListener(
      index: index,
      child: SizedBox(
        key: ValueKey('row_drag_${row.id}'),
        width: size,
        height: 40.h,
        child: Icon(
          Icons.drag_indicator,
          color: AppColors.textMuted,
          size: 20.sp,
        ),
      ),
    );
  }

  Widget _columnBadge(int c) => Container(
    width: 18.w,
    height: 18.w,
    margin: EdgeInsetsDirectional.only(start: 2.w),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.line,
      borderRadius: BorderRadius.circular(5.r),
    ),
    child: Text(
      '${c + 1}',
      style: AppTextTheme.labelSmall9Bold.copyWith(color: AppColors.textMuted),
    ),
  );

  Widget _emptyColumnLine({required bool first}) => Row(
    children: [
      _leading(first: first),
      Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
          child: Text(
            'receipt_designer.empty_column'.tr(),
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
      ),
    ],
  );

  Widget _draggableLine(
    BuildContext context,
    ReceiptElement el,
    int colIndex, {
    required bool first,
  }) {
    final line = _line(context, el, colIndex, first: first);
    return LongPressDraggable<String>(
      data: el.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 220.w,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.mainAppColor),
          ),
          child: Row(
            children: [
              _tile(el),
              SizedBox(width: 10.w),
              Expanded(child: _name(el)),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: line),
      child: line,
    );
  }

  Widget _line(
    BuildContext context,
    ReceiptElement el,
    int colIndex, {
    required bool first,
  }) {
    final on = el.visible;
    return InkWell(
      key: ValueKey('element_line_${el.id}'),
      borderRadius: BorderRadius.circular(12.r),
      onTap: () {
        if (el.id == selectedId) {
          onEdit(el);
        } else {
          cubit.select(el.id);
        }
      },
      child: SizedBox(
        height: 46.h,
        child: Row(
          children: [
            _leading(first: first),
            Opacity(opacity: on ? 1 : 0.5, child: _tile(el)),
            SizedBox(width: 10.w),
            Expanded(
              child: Opacity(opacity: on ? 1 : 0.5, child: _name(el)),
            ),
            _eye(el),
            _menu(el, colIndex),
          ],
        ),
      ),
    );
  }

  Widget _tile(ReceiptElement el) {
    final on = el.visible;
    return Container(
      key: ValueKey('element_tile_${el.id}'),
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: on ? AppColors.backgroundColor2 : AppColors.line,
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: Icon(
        elIcon(el.type),
        size: 18.sp,
        color: on ? AppColors.mainAppColor : AppColors.textMuted,
      ),
    );
  }

  Widget _name(ReceiptElement el) => Text(
    elLabel(el.type),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextTheme.body2.copyWith(
      fontWeight: FontWeight.w500,
      color: el.visible ? AppColors.textDark : AppColors.textMuted,
    ),
  );

  Widget _eye(ReceiptElement el) => IconButton(
    key: ValueKey('element_eye_${el.id}'),
    tooltip: el.visible
        ? 'receipt_designer.hide'.tr()
        : 'receipt_designer.show'.tr(),
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: 36.w, height: 36.w),
    onPressed: () => cubit.toggleVisibility(el.id),
    icon: Icon(
      el.visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      size: 20.sp,
      color: AppColors.secondaryAppColor,
    ),
  );

  Widget _menu(ReceiptElement el, int colIndex) {
    final lastCol = row.columns.length - 1;
    return PopupMenuButton<String>(
      key: ValueKey('element_menu_${el.id}'),
      padding: EdgeInsets.zero,
      tooltip: 'receipt_designer.edit_props'.tr(),
      child: SizedBox(
        width: 30.w,
        height: 36.w,
        child: Icon(
          Icons.more_vert,
          size: 20.sp,
          color: AppColors.secondaryAppColor,
        ),
      ),
      onSelected: (v) {
        switch (v) {
          case 'edit':
            cubit.select(el.id);
            onEdit(el);
          case 'visibility':
            cubit.toggleVisibility(el.id);
          case 'duplicate':
            cubit.duplicateElement(el.id);
          case 'prev':
            cubit.moveElement(el.id, row.id, colIndex - 1);
          case 'next':
            cubit.moveElement(el.id, row.id, colIndex + 1);
          case 'above':
            cubit.moveElementToNewRow(el.id, below: false);
          case 'below':
            cubit.moveElementToNewRow(el.id, below: true);
          case 'remove':
            cubit.removeElement(el.id);
        }
      },
      itemBuilder: (_) => [
        _menuItem('edit', Icons.tune, 'receipt_designer.edit_props'.tr()),
        _menuItem(
          'visibility',
          el.visible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          el.visible
              ? 'receipt_designer.hide'.tr()
              : 'receipt_designer.show'.tr(),
        ),
        _menuItem(
          'duplicate',
          Icons.copy_all_outlined,
          'receipt_designer.duplicate'.tr(),
        ),
        if (colIndex > 0)
          _menuItem(
            'prev',
            Icons.arrow_back,
            'receipt_designer.move_prev_col'.tr(),
          ),
        if (colIndex < lastCol)
          _menuItem(
            'next',
            Icons.arrow_forward,
            'receipt_designer.move_next_col'.tr(),
          ),
        _menuItem(
          'above',
          Icons.vertical_align_top,
          'receipt_designer.new_row_above'.tr(),
        ),
        _menuItem(
          'below',
          Icons.vertical_align_bottom,
          'receipt_designer.new_row_below'.tr(),
        ),
        _menuItem(
          'remove',
          Icons.delete_outline,
          'receipt_designer.remove'.tr(),
          danger: true,
        ),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    bool danger = false,
  }) {
    final color = danger ? AppColors.red : AppColors.textDark;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: danger ? AppColors.red : AppColors.textMuted,
          ),
          SizedBox(width: 10.w),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
