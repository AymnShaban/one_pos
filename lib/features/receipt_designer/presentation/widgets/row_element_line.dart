import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';
import 'element_line_menu.dart';
import 'element_ui.dart';

class RowDragHandle extends StatelessWidget {
  const RowDragHandle({
    super.key,
    required this.rowId,
    required this.index,
    required this.visible,
  });

  final String rowId;
  final int index;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final size = 30.w;
    if (!visible) return SizedBox(width: size);
    return ReorderableDragStartListener(
      index: index,
      child: SizedBox(
        key: ValueKey('row_drag_$rowId'),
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
}

class RowElementLine extends StatelessWidget {
  const RowElementLine({
    super.key,
    required this.element,
    required this.row,
    required this.columnIndex,
    required this.selectedId,
    required this.leading,
    required this.bloc,
    required this.onEdit,
  });

  final ReceiptElement element;
  final ReceiptRow row;
  final int columnIndex;
  final String? selectedId;
  final Widget leading;
  final ReceiptDesignerBloc bloc;
  final void Function(ReceiptElement) onEdit;

  @override
  Widget build(BuildContext context) {
    final el = element;
    final on = el.visible;
    final line = InkWell(
      key: ValueKey('element_line_${el.id}'),
      borderRadius: BorderRadius.circular(12.r),
      onTap: () {
        if (el.id == selectedId) {
          onEdit(el);
        } else {
          bloc.add(ReceiptDesignerElementSelected(el.id));
        }
      },
      child: SizedBox(
        height: 46.h,
        child: Row(
          children: [
            leading,
            Opacity(
              opacity: on ? 1 : 0.5,
              child: ElementTypeTile(element: el),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Opacity(
                opacity: on ? 1 : 0.5,
                child: ElementName(element: el),
              ),
            ),
            _VisibilityButton(
              element: el,
              onPressed: () =>
                  bloc.add(ReceiptDesignerVisibilityToggled(el.id)),
            ),
            ElementLineMenu(
              element: el,
              row: row,
              columnIndex: columnIndex,
              bloc: bloc,
              onEdit: onEdit,
            ),
          ],
        ),
      ),
    );
    return LongPressDraggable<String>(
      data: el.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: _DragFeedback(element: el),
      childWhenDragging: Opacity(opacity: 0.35, child: line),
      child: line,
    );
  }
}

class ElementTypeTile extends StatelessWidget {
  const ElementTypeTile({super.key, required this.element});

  final ReceiptElement element;

  @override
  Widget build(BuildContext context) {
    final on = element.visible;
    return Container(
      key: ValueKey('element_tile_${element.id}'),
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: on ? AppColors.backgroundColor2 : AppColors.line,
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: Icon(
        elIcon(element.type),
        size: 18.sp,
        color: on ? AppColors.mainAppColor : AppColors.textMuted,
      ),
    );
  }
}

class ElementName extends StatelessWidget {
  const ElementName({super.key, required this.element});

  final ReceiptElement element;

  @override
  Widget build(BuildContext context) {
    return Text(
      elLabel(element.type),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.body2.copyWith(
        fontWeight: FontWeight.w500,
        color: element.visible ? AppColors.textDark : AppColors.textMuted,
      ),
    );
  }
}

class _VisibilityButton extends StatelessWidget {
  const _VisibilityButton({required this.element, required this.onPressed});

  final ReceiptElement element;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final visible = element.visible;
    return IconButton(
      key: ValueKey('element_eye_${element.id}'),
      tooltip: visible
          ? 'receipt_designer.hide'.tr()
          : 'receipt_designer.show'.tr(),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: 36.w, height: 36.w),
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20.sp,
        color: AppColors.secondaryAppColor,
      ),
    );
  }
}

class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.element});

  final ReceiptElement element;

  @override
  Widget build(BuildContext context) {
    return Material(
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
            ElementTypeTile(element: element),
            SizedBox(width: 10.w),
            Expanded(child: ElementName(element: element)),
          ],
        ),
      ),
    );
  }
}
