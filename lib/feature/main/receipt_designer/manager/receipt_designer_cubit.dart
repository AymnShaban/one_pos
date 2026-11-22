import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/company_receipt_config.dart';
import '../data/models/receipt_template.dart';
import '../data/receipt_template_store.dart';

class ReceiptDesignerState {
  final ReceiptTemplate draft;
  final CompanyReceiptConfig company;
  final String? selectedId;
  final bool dirty; // unsaved changes vs the stored draft/active
  final bool loaded;

  const ReceiptDesignerState({
    this.draft = const ReceiptTemplate(),
    this.company = CompanyReceiptConfig.empty,
    this.selectedId,
    this.dirty = false,
    this.loaded = false,
  });

  ReceiptElement? get selected {
    if (selectedId == null) return null;
    for (final e in draft.elements) {
      if (e.id == selectedId) return e;
    }
    return null;
  }

  ReceiptDesignerState copyWith({
    ReceiptTemplate? draft,
    CompanyReceiptConfig? company,
    Object? selectedId = _unset,
    bool? dirty,
    bool? loaded,
  }) => ReceiptDesignerState(
    draft: draft ?? this.draft,
    company: company ?? this.company,
    selectedId: selectedId == _unset ? this.selectedId : selectedId as String?,
    dirty: dirty ?? this.dirty,
    loaded: loaded ?? this.loaded,
  );

  static const _unset = Object();
}

// Mutable scratch types used for row/column edits, converted back to the
// immutable model on commit.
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

/// Owns the editable template + company config and persists via the
/// company-isolated [ReceiptTemplateStore]. Edits stay in memory until [save],
/// which writes the layout every print uses.
///
/// The template is a list of [ReceiptRow]s, each holding 1–4 [ReceiptColumn]s.
/// This cubit exposes row/column operations (reorder, change column count &
/// widths, move elements between rows/columns, duplicate) on top of the
/// per-element property edits.
class ReceiptDesignerCubit extends Cubit<ReceiptDesignerState> {
  final ReceiptTemplateStore _store;
  int _seq = 0;

  ReceiptDesignerCubit(this._store) : super(const ReceiptDesignerState());

  void load() {
    emit(
      ReceiptDesignerState(
        draft: _store.loadDraft(),
        company: _store.loadCompany(),
        dirty: _store.hasDraft,
        loaded: true,
      ),
    );
  }

  void select(String? id) => emit(state.copyWith(selectedId: id));

  void setPaperWidth(ReceiptPaperWidth w) =>
      _mutate(state.draft.copyWith(paperWidth: w));

  // ── Per-element property edits ──────────────────────────────────────────

  void toggleVisibility(String id) =>
      _mutate(_mapElement(id, (e) => e.copyWith(visible: !e.visible)));

  void updateSelected({
    ReceiptAlign? align,
    double? fontSize,
    bool? bold,
    String? customText,
    double? logoHeight,
    int? spacing,
  }) {
    final id = state.selectedId;
    if (id == null) return;
    _mutate(
      _mapElement(
        id,
        (e) => e.copyWith(
          align: align,
          fontSize: fontSize,
          bold: bold,
          customText: customText,
          logoHeight: logoHeight,
          spacing: spacing,
        ),
      ),
    );
  }

  /// Adds a new element as its own full-width row at the end.
  void addElement(ReceiptElementType type) {
    final el = ReceiptElement(
      id: _genId(type.name),
      type: type,
      align: type.isFinancial ? ReceiptAlign.right : ReceiptAlign.center,
    );
    final rows = [...state.draft.rows, ReceiptRow.single(_genRowId(el.id), el)];
    _mutate(state.draft.copyWith(rows: rows), select: el.id);
  }

  /// Removes an element; a row left completely empty is dropped.
  void removeElement(String id) {
    final rows = _mutableRows()
      ..forEach((r) {
        for (final c in r.columns) {
          c.elements.removeWhere((e) => e.id == id);
        }
      });
    emit(
      state.copyWith(
        draft: state.draft.copyWith(rows: _commitRows(rows)),
        selectedId: null,
        dirty: true,
      ),
    );
  }

  /// Duplicates an element directly after itself in the same column.
  void duplicateElement(String id) {
    final rows = _mutableRows();
    for (final r in rows) {
      for (final c in r.columns) {
        final i = c.elements.indexWhere((e) => e.id == id);
        if (i >= 0) {
          c.elements.insert(i + 1, _clone(c.elements[i]));
          _mutate(state.draft.copyWith(rows: _commitRows(rows)));
          return;
        }
      }
    }
  }

  // ── Row / column structure ──────────────────────────────────────────────

  void reorderRows(int oldIndex, int newIndex) {
    final rows = [...state.draft.rows];
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= rows.length) return;
    final item = rows.removeAt(oldIndex);
    rows.insert(newIndex.clamp(0, rows.length), item);
    _mutate(state.draft.copyWith(rows: rows));
  }

  /// Sets a row's column count to 1–4. Extra columns are added empty; removing
  /// columns merges their elements into the last kept column. Widths reset to
  /// equal (change them with [setRowColumnFlex]).
  void setRowColumnCount(String rowId, int count) {
    count = count.clamp(1, 4);
    final rows = _mutableRows();
    final row = rows
        .where((r) => r.id == rowId)
        .cast<_MRow?>()
        .firstWhere((_) => true, orElse: () => null);
    if (row == null || count == row.columns.length) return;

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
      c.flex = 1; // equal widths after a count change
    }
    _mutate(state.draft.copyWith(rows: _commitRows(rows)));
  }

  /// Sets a row's column proportions (e.g. `[7, 3]` → 70/30). Ignored unless
  /// [flexes] matches the row's column count.
  void setRowColumnFlex(String rowId, List<int> flexes) {
    final rows = _mutableRows();
    for (final r in rows) {
      if (r.id != rowId) continue;
      if (flexes.length != r.columns.length) return;
      for (var i = 0; i < r.columns.length; i++) {
        r.columns[i].flex = flexes[i].clamp(1, 100);
      }
      _mutate(state.draft.copyWith(rows: _commitRows(rows)));
      return;
    }
  }

  // ── Moving elements ──────────────────────────────────────────────────────

  /// Moves [elementId] into ([toRowId], [toColumnIndex]) at [toElementIndex]
  /// (appended when null). A source row left empty is dropped.
  void moveElement(
    String elementId,
    String toRowId,
    int toColumnIndex, {
    int? toElementIndex,
  }) {
    final rows = _mutableRows();
    final moved = _extract(rows, elementId);
    if (moved == null) return;

    final target = rows
        .where((r) => r.id == toRowId)
        .cast<_MRow?>()
        .firstWhere((_) => true, orElse: () => null);
    if (target == null) {
      // Target row vanished (it only held the moved element) → put it back as
      // its own row rather than lose it.
      rows.add(
        _MRow(_genRowId(moved.id), [
          _MCol(1, [moved]),
        ]),
      );
      _mutate(state.draft.copyWith(rows: _commitRows(rows)));
      return;
    }
    final col =
        target.columns[toColumnIndex.clamp(0, target.columns.length - 1)];
    final at = (toElementIndex ?? col.elements.length).clamp(
      0,
      col.elements.length,
    );
    col.elements.insert(at, moved);
    _mutate(state.draft.copyWith(rows: _commitRows(rows)));
  }

  /// Moves [elementId] out into a brand-new full-width row immediately above or
  /// below its current row.
  void moveElementToNewRow(String elementId, {required bool below}) {
    final rows = _mutableRows();
    final srcIndex = rows.indexWhere(
      (r) => r.columns.any((c) => c.elements.any((e) => e.id == elementId)),
    );
    if (srcIndex < 0) return;
    final moved = _extract(rows, elementId);
    if (moved == null) return;
    final newRow = _MRow(_genRowId(moved.id), [
      _MCol(1, [moved]),
    ]);
    rows.insert(
      (below ? srcIndex + 1 : srcIndex).clamp(0, rows.length),
      newRow,
    );
    _mutate(state.draft.copyWith(rows: _commitRows(rows)));
  }

  // ── Company / persistence ────────────────────────────────────────────────

  Future<void> updateCompany(CompanyReceiptConfig c) async {
    await _store.saveCompany(c);
    emit(state.copyWith(company: c));
  }

  /// The designer's **Save**: persists the edited layout as THE layout every
  /// print uses (one source of truth — no separate "apply" step). Throws if
  /// the store write fails, leaving [ReceiptDesignerState.dirty] true.
  Future<void> save() async {
    final stored = await _store.save(state.draft);
    emit(state.copyWith(draft: stored, dirty: false));
  }

  /// "Spacing between elements" (see [ReceiptSpacing]); clamped to range.
  void setElementSpacing(int units) {
    final u = ReceiptSpacing.clamp(units);
    if (u == state.draft.elementSpacing) return;
    _mutate(state.draft.copyWith(elementSpacing: u));
  }

  Future<void> saveDraft() async {
    await _store.saveDraft(state.draft);
    emit(state.copyWith(dirty: false));
  }

  Future<void> activate() async {
    await _store.activate(state.draft);
    emit(state.copyWith(dirty: false));
  }

  Future<void> resetToDefault() async {
    await _store.resetToDefault();
    emit(
      state.copyWith(
        draft: ReceiptTemplate.defaultTemplate(width: state.draft.paperWidth),
        selectedId: null,
        dirty: false,
      ),
    );
  }

  // ── Internals ────────────────────────────────────────────────────────────

  String _genId(String base) =>
      '${base}_${_seq++}_${DateTime.now().microsecondsSinceEpoch}';
  String _genRowId(String base) => 'row_${_genId(base)}';

  ReceiptElement _clone(ReceiptElement e) => ReceiptElement(
    id: _genId(e.type.name),
    type: e.type,
    visible: e.visible,
    align: e.align,
    fontSize: e.fontSize,
    bold: e.bold,
    customText: e.customText,
    logoHeight: e.logoHeight,
    spacing: e.spacing,
  );

  /// Replaces the element with [id] (if present) via [fn], preserving structure.
  ReceiptTemplate _mapElement(
    String id,
    ReceiptElement Function(ReceiptElement) fn,
  ) {
    final rows = [
      for (final row in state.draft.rows)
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
    return state.draft.copyWith(rows: rows);
  }

  List<_MRow> _mutableRows() => [
    for (final r in state.draft.rows)
      _MRow(r.id, [
        for (final c in r.columns) _MCol(c.flex, [...c.elements]),
      ]),
  ];

  /// Removes and returns the element with [id] from [rows], or null.
  ReceiptElement? _extract(List<_MRow> rows, String id) {
    for (final r in rows) {
      for (final c in r.columns) {
        final i = c.elements.indexWhere((e) => e.id == id);
        if (i >= 0) return c.elements.removeAt(i);
      }
    }
    return null;
  }

  /// Converts scratch rows back to the immutable model, dropping fully-empty
  /// rows so deletions/moves never leave a blank band.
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

  void _mutate(ReceiptTemplate t, {String? select}) {
    emit(
      state.copyWith(
        draft: t,
        dirty: true,
        selectedId: select ?? state.selectedId,
      ),
    );
  }
}
