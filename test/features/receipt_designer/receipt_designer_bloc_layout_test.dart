import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';

Future<ReceiptDesignerBloc> _cubit() async {
  final bloc = ReceiptDesignerBloc(
    ReceiptTemplateStore(kv: InMemoryKeyValueStore(), companyKey: () => 'test'),
  );
  await bloc.dispatch(ReceiptDesignerLoadRequested());
  return bloc;
}

void main() {
  group('ReceiptDesignerBloc — row/column layout', () {
    test('load yields the default template (single-column rows except the '
        'half divider)', () async {
      final c = await _cubit();
      expect(c.state.loaded, isTrue);
      expect(c.state.draft.rows, isNotEmpty);
      final t = c.state.draft;
      final multi = t.rows.where((r) => r.columns.length > 1).toList();
      expect(multi.map((r) => r.id), ['row_info_end']);
      expect(
        multi.single.columns.first.elements.single.type,
        ReceiptElementType.divider,
      );
      expect(multi.single.columns.last.elements, isEmpty);
    });

    test('addElement appends a new full-width row and selects it', () async {
      final c = await _cubit();
      final before = c.state.draft.rows.length;
      await c.dispatch(
        ReceiptDesignerElementAdded(ReceiptElementType.customText),
      );
      expect(c.state.draft.rows.length, before + 1);
      expect(c.state.draft.rows.last.columns.length, 1);
      expect(c.state.selectedId, isNotNull);
      expect(c.state.dirty, isTrue);
    });

    test('setRowColumnCount splits a row into empty extra columns', () async {
      final c = await _cubit();
      final rowId = c.state.draft.rows.first.id;
      await c.dispatch(ReceiptDesignerRowColumnCountChanged(rowId, 3));
      final row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
      expect(row.columns.length, 3);
      expect(row.columns[0].elements.length, 1);
      expect(row.columns[1].elements, isEmpty);
      expect(row.columns[2].elements, isEmpty);
      expect(row.columns.every((col) => col.flex == 1), isTrue);
    });

    test(
      'reducing column count merges tail columns into the last kept one',
      () async {
        final c = await _cubit();
        final rowId = c.state.draft.rows.first.id;
        final firstElId = c.state.draft.rows.first.elements.first.id;
        await c.dispatch(ReceiptDesignerRowColumnCountChanged(rowId, 2));
        final otherId = c.state.draft.elements
            .firstWhere((e) => e.id != firstElId)
            .id;
        await c.dispatch(ReceiptDesignerElementMoved(otherId, rowId, 1));
        await c.dispatch(ReceiptDesignerRowColumnCountChanged(rowId, 1));
        final row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
        expect(row.columns.length, 1);
        expect(row.columns.first.elements.map((e) => e.id), contains(otherId));
        expect(
          row.columns.first.elements.map((e) => e.id),
          contains(firstElId),
        );
      },
    );

    test(
      'setRowColumnFlex applies matching proportions, ignores mismatched',
      () async {
        final c = await _cubit();
        final rowId = c.state.draft.rows.first.id;
        await c.dispatch(ReceiptDesignerRowColumnCountChanged(rowId, 2));
        await c.dispatch(ReceiptDesignerRowColumnFlexChanged(rowId, [7, 3]));
        var row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
        expect(row.columns.map((col) => col.flex), [7, 3]);
        await c.dispatch(ReceiptDesignerRowColumnFlexChanged(rowId, [1, 1, 1]));
        row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
        expect(row.columns.map((col) => col.flex), [7, 3]);
      },
    );

    test('moveElement relocates an element between columns', () async {
      final c = await _cubit();
      final rowId = c.state.draft.rows.first.id;
      await c.dispatch(ReceiptDesignerRowColumnCountChanged(rowId, 2));
      final elId = c.state.draft.elements
          .firstWhere((e) => e.type == ReceiptElementType.total)
          .id;
      await c.dispatch(ReceiptDesignerElementMoved(elId, rowId, 1));
      final row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
      expect(row.columns[1].elements.map((e) => e.id), contains(elId));
      expect(
        c.state.draft.rows
            .where((r) => r.id != rowId)
            .expand((r) => r.elements)
            .map((e) => e.id),
        isNot(contains(elId)),
      );
    });

    test('moveElementToNewRow creates a new row below', () async {
      final c = await _cubit();
      final rowCount = c.state.draft.rows.length;
      final elId = c.state.draft.elements.first.id;
      await c.dispatch(ReceiptDesignerElementMovedToNewRow(elId, below: true));
      expect(c.state.draft.elements.where((e) => e.id == elId).length, 1);
      expect(c.state.draft.rows.length, rowCount);
    });

    test(
      'duplicateElement inserts a clone with a new id after the original',
      () async {
        final c = await _cubit();
        final total = c.state.draft.elements.firstWhere(
          (e) => e.type == ReceiptElementType.total,
        );
        final beforeCount = c.state.draft.elements
            .where((e) => e.type == total.type)
            .length;
        await c.dispatch(ReceiptDesignerElementDuplicated(total.id));
        final totals = c.state.draft.elements
            .where((e) => e.type == ReceiptElementType.total)
            .toList();
        expect(totals.length, beforeCount + 1);
        expect(totals.map((e) => e.id).toSet().length, totals.length);
      },
    );

    test('removeElement drops the now-empty row', () async {
      final c = await _cubit();
      final rowCount = c.state.draft.rows.length;
      final elId = c.state.draft.rows.first.elements.first.id;
      await c.dispatch(ReceiptDesignerElementRemoved(elId));
      expect(c.state.draft.rows.length, rowCount - 1);
      expect(c.state.draft.elements.any((e) => e.id == elId), isFalse);
    });

    test('reorderRows moves a row', () async {
      final c = await _cubit();
      final firstId = c.state.draft.rows.first.id;
      await c.dispatch(ReceiptDesignerRowsReordered(0, 2));
      expect(c.state.draft.rows.first.id, isNot(firstId));
      expect(c.state.draft.rows.any((r) => r.id == firstId), isTrue);
    });

    test(
      'toggleVisibility flips an element regardless of its row/column',
      () async {
        final c = await _cubit();
        final el = c.state.draft.elements.first;
        final before = el.visible;
        await c.dispatch(ReceiptDesignerVisibilityToggled(el.id));
        final after = c.state.draft.elements
            .firstWhere((e) => e.id == el.id)
            .visible;
        expect(after, !before);
      },
    );
  });
}
