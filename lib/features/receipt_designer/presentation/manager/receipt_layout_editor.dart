part of 'receipt_designer_bloc.dart';

class _MRow {
  _MRow(this.id, this.columns);
  final String id;
  final List<_MCol> columns;
  bool get isEmpty => columns.every((c) => c.elements.isEmpty);
}

class _MCol {
  _MCol(this.flex, this.elements);
  int flex;
  final List<ReceiptElement> elements;
}

class _ReceiptLayoutEditor {
  int _seq = 0;

  String genId(String base) =>
      '${base}_${_seq++}_${DateTime.now().microsecondsSinceEpoch}';

  String genRowId(String base) => 'row_${genId(base)}';

  ReceiptElement clone(ReceiptElement e) => ReceiptElement(
    id: genId(e.type.name),
    type: e.type,
    visible: e.visible,
    align: e.align,
    fontSize: e.fontSize,
    bold: e.bold,
    customText: e.customText,
    logoHeight: e.logoHeight,
    spacing: e.spacing,
  );

  ReceiptTemplate mapElement(
    ReceiptTemplate draft,
    String id,
    ReceiptElement Function(ReceiptElement) fn,
  ) {
    final rows = [
      for (final row in draft.rows)
        row.copyWith(
          columns: [
            for (final col in row.columns)
              col.copyWith(
                elements: [
                  for (final el in col.elements) el.id == id ? fn(el) : el,
                ],
              ),
          ],
        ),
    ];
    return draft.copyWith(rows: rows);
  }

  List<ReceiptRow> removeElement(ReceiptTemplate draft, String id) {
    final rows = _mutableRows(draft)
      ..forEach((r) {
        for (final c in r.columns) {
          c.elements.removeWhere((e) => e.id == id);
        }
      });
    return _commitRows(rows);
  }

  List<ReceiptRow>? duplicateElement(ReceiptTemplate draft, String id) {
    final rows = _mutableRows(draft);
    for (final r in rows) {
      for (final c in r.columns) {
        final i = c.elements.indexWhere((e) => e.id == id);
        if (i >= 0) {
          c.elements.insert(i + 1, clone(c.elements[i]));
          return _commitRows(rows);
        }
      }
    }
    return null;
  }

  List<ReceiptRow>? reorderRows(
    ReceiptTemplate draft,
    int oldIndex,
    int newIndex,
  ) {
    final rows = [...draft.rows];
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= rows.length) return null;
    final item = rows.removeAt(oldIndex);
    rows.insert(newIndex.clamp(0, rows.length), item);
    return rows;
  }

  List<ReceiptRow>? setRowColumnCount(
    ReceiptTemplate draft,
    String rowId,
    int count,
  ) {
    count = count.clamp(1, 4);
    final rows = _mutableRows(draft);
    final row = _findRow(rows, rowId);
    if (row == null || count == row.columns.length) return null;

    if (count > row.columns.length) {
      while (row.columns.length < count) {
        row.columns.add(_MCol(1, []));
      }
    } else {
      final tail = row.columns.sublist(count);
      final last = row.columns[count - 1];
      for (final c in tail) {
        last.elements.addAll(c.elements);
      }
      row.columns.removeRange(count, row.columns.length);
    }
    for (final c in row.columns) {
      c.flex = 1;
    }
    return _commitRows(rows);
  }

  List<ReceiptRow>? setRowColumnFlex(
    ReceiptTemplate draft,
    String rowId,
    List<int> flexes,
  ) {
    final rows = _mutableRows(draft);
    for (final r in rows) {
      if (r.id != rowId) continue;
      if (flexes.length != r.columns.length) return null;
      for (var i = 0; i < r.columns.length; i++) {
        r.columns[i].flex = flexes[i].clamp(1, 100);
      }
      return _commitRows(rows);
    }
    return null;
  }

  List<ReceiptRow>? moveElement(
    ReceiptTemplate draft,
    String elementId,
    String toRowId,
    int toColumnIndex, {
    int? toElementIndex,
  }) {
    final rows = _mutableRows(draft);
    final moved = _extract(rows, elementId);
    if (moved == null) return null;

    final target = _findRow(rows, toRowId);
    if (target == null) {
      rows.add(
        _MRow(genRowId(moved.id), [
          _MCol(1, [moved]),
        ]),
      );
      return _commitRows(rows);
    }
    final col =
        target.columns[toColumnIndex.clamp(0, target.columns.length - 1)];
    final at = (toElementIndex ?? col.elements.length).clamp(
      0,
      col.elements.length,
    );
    col.elements.insert(at, moved);
    return _commitRows(rows);
  }

  List<ReceiptRow>? moveElementToNewRow(
    ReceiptTemplate draft,
    String elementId, {
    required bool below,
  }) {
    final rows = _mutableRows(draft);
    final srcIndex = rows.indexWhere(
      (r) => r.columns.any((c) => c.elements.any((e) => e.id == elementId)),
    );
    if (srcIndex < 0) return null;
    final moved = _extract(rows, elementId);
    if (moved == null) return null;
    final newRow = _MRow(genRowId(moved.id), [
      _MCol(1, [moved]),
    ]);
    rows.insert(
      (below ? srcIndex + 1 : srcIndex).clamp(0, rows.length),
      newRow,
    );
    return _commitRows(rows);
  }

  _MRow? _findRow(List<_MRow> rows, String id) => rows
      .where((r) => r.id == id)
      .cast<_MRow?>()
      .firstWhere((_) => true, orElse: () => null);

  List<_MRow> _mutableRows(ReceiptTemplate draft) => [
    for (final r in draft.rows)
      _MRow(r.id, [
        for (final c in r.columns) _MCol(c.flex, [...c.elements]),
      ]),
  ];

  ReceiptElement? _extract(List<_MRow> rows, String id) {
    for (final r in rows) {
      for (final c in r.columns) {
        final i = c.elements.indexWhere((e) => e.id == id);
        if (i >= 0) return c.elements.removeAt(i);
      }
    }
    return null;
  }

  List<ReceiptRow> _commitRows(List<_MRow> rows) => [
    for (final r in rows)
      if (!r.isEmpty)
        ReceiptRow(
          id: r.id,
          columns: [
            for (final c in r.columns)
              ReceiptColumn(flex: c.flex, elements: c.elements),
          ],
        ),
  ];
}
