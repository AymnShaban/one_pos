import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../manager/receipt_designer_bloc.dart';
import 'add_element_bar.dart';
import 'designer_empty_layout.dart';
import 'element_library_sheet.dart';
import 'element_properties_sheet.dart';
import 'protected_branding_tile.dart';
import 'row_editor_card.dart';

class DesignerElementsTab extends StatelessWidget {
  const DesignerElementsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReceiptDesignerBloc>();
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: BlocBuilder<ReceiptDesignerBloc, ReceiptDesignerState>(
                buildWhen: (p, c) =>
                    p.draft.rows != c.draft.rows ||
                    p.selectedId != c.selectedId,
                builder: (context, s) {
                  final rows = s.draft.rows;
                  return ReorderableListView.builder(
                    key: const ValueKey('designer_rows_list'),
                    padding: EdgeInsets.all(12.w),
                    buildDefaultDragHandles: false,
                    itemCount: rows.length,
                    // ignore: deprecated_member_use
                    onReorder: (oldIndex, newIndex) => bloc.add(
                      ReceiptDesignerRowsReordered(oldIndex, newIndex),
                    ),
                    proxyDecorator: (child, index, anim) =>
                        Material(color: Colors.transparent, child: child),
                    header: rows.isEmpty ? const DesignerEmptyLayout() : null,
                    footer: Padding(
                      padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
                      child: const ProtectedBrandingTile(),
                    ),
                    itemBuilder: (context, i) => Padding(
                      key: ValueKey(rows[i].id),
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: RowEditorCard(
                        row: rows[i],
                        index: i,
                        selectedId: s.selectedId,
                        bloc: bloc,
                        onEdit: (el) =>
                            ElementPropertiesSheet.show(context, el.id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        AddElementBar(
          onPressed: () => ElementLibrarySheet.show(
            context,
            onSelected: (t) => bloc.add(ReceiptDesignerElementAdded(t)),
          ),
        ),
      ],
    );
  }
}
