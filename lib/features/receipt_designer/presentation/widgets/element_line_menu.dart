import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';

class ElementLineMenu extends StatelessWidget {
  const ElementLineMenu({
    super.key,
    required this.element,
    required this.row,
    required this.columnIndex,
    required this.bloc,
    required this.onEdit,
  });

  final ReceiptElement element;
  final ReceiptRow row;
  final int columnIndex;
  final ReceiptDesignerBloc bloc;
  final void Function(ReceiptElement) onEdit;

  void _onSelected(String v) {
    final el = element;
    switch (v) {
      case 'edit':
        bloc.add(ReceiptDesignerElementSelected(el.id));
        onEdit(el);
      case 'visibility':
        bloc.add(ReceiptDesignerVisibilityToggled(el.id));
      case 'duplicate':
        bloc.add(ReceiptDesignerElementDuplicated(el.id));
      case 'prev':
        bloc.add(ReceiptDesignerElementMoved(el.id, row.id, columnIndex - 1));
      case 'next':
        bloc.add(ReceiptDesignerElementMoved(el.id, row.id, columnIndex + 1));
      case 'above':
        bloc.add(ReceiptDesignerElementMovedToNewRow(el.id, below: false));
      case 'below':
        bloc.add(ReceiptDesignerElementMovedToNewRow(el.id, below: true));
      case 'remove':
        bloc.add(ReceiptDesignerElementRemoved(el.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final el = element;
    final lastCol = row.columns.length - 1;
    return PopupMenuButton<String>(
      key: ValueKey('element_menu_${el.id}'),
      padding: EdgeInsets.zero,
      tooltip: 'receipt_designer.edit_props'.tr(),
      onSelected: _onSelected,
      itemBuilder: (_) => [
        _item('edit', Icons.tune, 'receipt_designer.edit_props'.tr()),
        _item(
          'visibility',
          el.visible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          el.visible
              ? 'receipt_designer.hide'.tr()
              : 'receipt_designer.show'.tr(),
        ),
        _item(
          'duplicate',
          Icons.copy_all_outlined,
          'receipt_designer.duplicate'.tr(),
        ),
        if (columnIndex > 0)
          _item(
            'prev',
            Icons.arrow_back,
            'receipt_designer.move_prev_col'.tr(),
          ),
        if (columnIndex < lastCol)
          _item(
            'next',
            Icons.arrow_forward,
            'receipt_designer.move_next_col'.tr(),
          ),
        _item(
          'above',
          Icons.vertical_align_top,
          'receipt_designer.new_row_above'.tr(),
        ),
        _item(
          'below',
          Icons.vertical_align_bottom,
          'receipt_designer.new_row_below'.tr(),
        ),
        _item(
          'remove',
          Icons.delete_outline,
          'receipt_designer.remove'.tr(),
          danger: true,
        ),
      ],
      child: SizedBox(
        width: 30.w,
        height: 36.w,
        child: Icon(
          Icons.more_vert,
          size: 20.sp,
          color: AppColors.secondaryAppColor,
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(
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
