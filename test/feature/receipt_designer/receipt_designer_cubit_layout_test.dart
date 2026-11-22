import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';

ReceiptDesignerCubit _cubit() => ReceiptDesignerCubit(
  ReceiptTemplateStore(kv: InMemoryKeyValueStore(), companyKey: () => 'test'),
)..load();

void main() {
  group('ReceiptDesignerCubit — row/column layout', () {
    test('load yields the default template as single-column rows', () {
      final c = _cubit();
      expect(c.state.loaded, isTrue);
      expect(c.state.draft.rows, isNotEmpty);
      expect(c.state.draft.rows.every((r) => r.columns.length == 1), isTrue);
    });

    test('addElement appends a new full-width row and selects it', () {
      final c = _cubit();
      final before = c.state.draft.rows.length;
      c.addElement(ReceiptElementType.customText);
      expect(c.state.draft.rows.length, before + 1);
      expect(c.state.draft.rows.last.columns.length, 1);
      expect(c.state.selectedId, isNotNull);
      expect(c.state.dirty, isTrue);
    });

    test('setRowColumnCount splits a row into empty extra columns', () {
      final c = _cubit();
      final rowId = c.state.draft.rows.first.id;
      c.setRowColumnCount(rowId, 3);
      final row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
      expect(row.columns.length, 3);
      expect(row.columns[0].elements.length, 1); // original stays in col 0
      expect(row.columns[1].elements, isEmpty);
      expect(row.columns[2].elements, isEmpty);
      expect(row.columns.every((col) => col.flex == 1), isTrue);
    });

    test(
      'reducing column count merges tail columns into the last kept one',
      () {
        final c = _cubit();
        final rowId = c.state.draft.rows.first.id;
        final firstElId = c.state.draft.rows.first.elements.first.id;
        c.setRowColumnCount(rowId, 2);
        // move a second element into column 1 so there is something to merge
        final otherId = c.state.draft.elements
            .firstWhere((e) => e.id != firstElId)
            .id;
        c.moveElement(otherId, rowId, 1);
        c.setRowColumnCount(rowId, 1);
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
      () {
        final c = _cubit();
        final rowId = c.state.draft.rows.first.id;
        c.setRowColumnCount(rowId, 2);
        c.setRowColumnFlex(rowId, [7, 3]);
        var row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
        expect(row.columns.map((col) => col.flex), [7, 3]);
        // wrong length → ignored
        c.setRowColumnFlex(rowId, [1, 1, 1]);
        row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
        expect(row.columns.map((col) => col.flex), [7, 3]);
      },
    );

    test('moveElement relocates an element between columns', () {
      final c = _cubit();
      final rowId = c.state.draft.rows.first.id;
      c.setRowColumnCount(rowId, 2);
      final elId = c.state.draft.elements
          .firstWhere((e) => e.type == ReceiptElementType.total)
          .id;
      c.moveElement(elId, rowId, 1);
      final row = c.state.draft.rows.firstWhere((r) => r.id == rowId);
      expect(row.columns[1].elements.map((e) => e.id), contains(elId));
      // and it's gone from wherever it was before
      expect(
        c.state.draft.rows
            .where((r) => r.id != rowId)
            .expand((r) => r.elements)
            .map((e) => e.id),
        isNot(contains(elId)),
      );
    });

    test('moveElementToNewRow creates a new row below', () {
      final c = _cubit();
      final rowCount = c.state.draft.rows.length;
      final elId = c.state.draft.elements.first.id; // alone in its row
      c.moveElementToNewRow(elId, below: true);
      // element moved out of (and emptied) its old single-element row, then a
      // new row created → net row count unchanged, element still present once.
      expect(c.state.draft.elements.where((e) => e.id == elId).length, 1);
      expect(c.state.draft.rows.length, rowCount);
    });

    test(
      'duplicateElement inserts a clone with a new id after the original',
      () {
        final c = _cubit();
        final total = c.state.draft.elements.firstWhere(
          (e) => e.type == ReceiptElementType.total,
        );
        final beforeCount = c.state.draft.elements
            .where((e) => e.type == total.type)
            .length;
        c.duplicateElement(total.id);
        final totals = c.state.draft.elements
            .where((e) => e.type == ReceiptElementType.total)
            .toList();
        expect(totals.length, beforeCount + 1);
        expect(totals.map((e) => e.id).toSet().length, totals.length); // unique
      },
    );

    test('removeElement drops the now-empty row', () {
      final c = _cubit();
      final rowCount = c.state.draft.rows.length;
      final elId = c.state.draft.rows.first.elements.first.id;
      c.removeElement(elId);
      expect(c.state.draft.rows.length, rowCount - 1);
      expect(c.state.draft.elements.any((e) => e.id == elId), isFalse);
    });

    test('reorderRows moves a row', () {
      final c = _cubit();
      final firstId = c.state.draft.rows.first.id;
      c.reorderRows(0, 2); // move first row forward
      expect(c.state.draft.rows.first.id, isNot(firstId));
      expect(c.state.draft.rows.any((r) => r.id == firstId), isTrue);
    });

    test('toggleVisibility flips an element regardless of its row/column', () {
      final c = _cubit();
      final el = c.state.draft.elements.first;
      final before = el.visible;
      c.toggleVisibility(el.id);
      final after = c.state.draft.elements
          .firstWhere((e) => e.id == el.id)
          .visible;
      expect(after, !before);
    });
  });
}
