import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';
import 'columns_selector.dart';
import 'row_element_line.dart';

class RowEditorCard extends StatelessWidget {
  const RowEditorCard({
    super.key,
    required this.row,
    required this.index,
    required this.selectedId,
    required this.bloc,
    required this.onEdit,
  });

  final ReceiptRow row;
  final int index;
  final String? selectedId;

  final ReceiptDesignerBloc bloc;
  final void Function(ReceiptElement) onEdit;

  bool get isSelected =>
      selectedId != null && row.elements.any((e) => e.id == selectedId);

  void _selectRow() {
    if (isSelected || row.elements.isEmpty) return;
    bloc.add(ReceiptDesignerElementSelected(row.elements.first.id));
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
              ...List.generate(
                row.columns.length,
                (c) => _ColumnDropZone(card: this, columnIndex: c),
              ),
              if (selected) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: const Divider(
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
                    onCount: (n) => bloc.add(
                      ReceiptDesignerRowColumnCountChanged(row.id, n),
                    ),
                    onFlex: (f) => bloc.add(
                      ReceiptDesignerRowColumnFlexChanged(row.id, f),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ColumnDropZone extends StatelessWidget {
  const _ColumnDropZone({required this.card, required this.columnIndex});

  final RowEditorCard card;
  final int columnIndex;

  @override
  Widget build(BuildContext context) {
    final row = card.row;
    final col = row.columns[columnIndex];
    final first = columnIndex == 0;
    final handle = RowDragHandle(
      rowId: row.id,
      index: card.index,
      visible: first,
    );
    final lines = col.elements.isEmpty
        ? [_EmptyColumnLine(leading: handle)]
        : col.elements
              .map(
                (el) => RowElementLine(
                  element: el,
                  row: row,
                  columnIndex: columnIndex,
                  selectedId: card.selectedId,
                  leading: handle,
                  bloc: card.bloc,
                  onEdit: card.onEdit,
                ),
              )
              .toList();
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => card.bloc.add(
        ReceiptDesignerElementMoved(d.data, row.id, columnIndex),
      ),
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
            if (row.columns.length > 1) _ColumnBadge(index: columnIndex),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: lines,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColumnBadge extends StatelessWidget {
  const _ColumnBadge({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.w,
      margin: EdgeInsetsDirectional.only(start: 2.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        '${index + 1}',
        style: AppTextTheme.labelSmall9Bold.copyWith(
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _EmptyColumnLine extends StatelessWidget {
  const _EmptyColumnLine({required this.leading});

  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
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
  }
}
