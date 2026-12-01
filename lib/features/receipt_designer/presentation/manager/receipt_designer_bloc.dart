import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/receipt_template_store.dart';
import '../../data/models/company_receipt_config.dart';
import '../../data/models/receipt_template.dart';

part 'receipt_designer_event.dart';
part 'receipt_designer_state.dart';
part 'receipt_layout_editor.dart';

typedef _Emit = Emitter<ReceiptDesignerState>;

class ReceiptDesignerBloc
    extends Bloc<ReceiptDesignerEvent, ReceiptDesignerState> {
  ReceiptDesignerBloc(this._store) : super(const ReceiptDesignerState()) {
    _on<ReceiptDesignerLoadRequested>(_onLoad);
    _on<ReceiptDesignerElementSelected>(
      (e, emit) => emit(state.copyWith(selectedId: e.id)),
    );
    _on<ReceiptDesignerPaperWidthChanged>(
      (e, emit) =>
          _mutate(emit, state.draft.copyWith(paperWidth: e.paperWidth)),
    );
    _on<ReceiptDesignerVisibilityToggled>(_onToggleVisibility);
    _on<ReceiptDesignerSelectedElementUpdated>(_onUpdateSelected);
    _on<ReceiptDesignerElementAdded>(_onAdd);
    _on<ReceiptDesignerElementRemoved>(_onRemove);
    _on<ReceiptDesignerElementDuplicated>(
      (e, emit) =>
          _mutateRows(emit, _editor.duplicateElement(state.draft, e.id)),
    );
    _on<ReceiptDesignerRowsReordered>(
      (e, emit) => _mutateRows(
        emit,
        _editor.reorderRows(state.draft, e.oldIndex, e.newIndex),
      ),
    );
    _on<ReceiptDesignerRowColumnCountChanged>(
      (e, emit) => _mutateRows(
        emit,
        _editor.setRowColumnCount(state.draft, e.rowId, e.count),
      ),
    );
    _on<ReceiptDesignerRowColumnFlexChanged>(
      (e, emit) => _mutateRows(
        emit,
        _editor.setRowColumnFlex(state.draft, e.rowId, e.flexes),
      ),
    );
    _on<ReceiptDesignerElementMoved>(_onMove);
    _on<ReceiptDesignerElementMovedToNewRow>(
      (e, emit) => _mutateRows(
        emit,
        _editor.moveElementToNewRow(state.draft, e.elementId, below: e.below),
      ),
    );
    _on<ReceiptDesignerElementSpacingChanged>(_onSpacing);
    _on<ReceiptDesignerCompanyUpdated>(
      (e, emit) => _updateCompany(emit, e.company),
    );
    _on<ReceiptDesignerCustomLogoRemoved>((e, emit) => _removeCustomLogo(emit));
    _on<ReceiptDesignerSaveRequested>(_onSave);
    _on<ReceiptDesignerDraftSaveRequested>(_onSaveDraft);
    _on<ReceiptDesignerActivateRequested>(_onActivate);
    _on<ReceiptDesignerResetRequested>(_onReset);
  }

  final ReceiptTemplateStore _store;
  final _ReceiptLayoutEditor _editor = _ReceiptLayoutEditor();

  bool get storageIsTemporary => !_store.isPersistent;

  Future<void> dispatch(ReceiptDesignerEvent event) {
    add(event);
    return event.done;
  }

  void _on<E extends ReceiptDesignerEvent>(
    FutureOr<void> Function(E event, _Emit emit) handler,
  ) {
    on<E>((event, emit) async {
      try {
        await handler(event, emit);
        event._done.complete();
      } catch (error, stackTrace) {
        addError(error, stackTrace);
        event._done.completeError(error, stackTrace);
      }
    });
  }

  void _onLoad(ReceiptDesignerLoadRequested e, _Emit emit) {
    emit(
      ReceiptDesignerState(
        draft: _store.loadDraft(),
        company: _store.loadCompany(),
        dirty: _store.hasDraft,
        loaded: true,
      ),
    );
  }

  void _onToggleVisibility(ReceiptDesignerVisibilityToggled e, _Emit emit) {
    _mutate(
      emit,
      _editor.mapElement(
        state.draft,
        e.id,
        (el) => el.copyWith(visible: !el.visible),
      ),
    );
  }

  void _onUpdateSelected(ReceiptDesignerSelectedElementUpdated e, _Emit emit) {
    final id = state.selectedId;
    if (id == null) return;
    _mutate(
      emit,
      _editor.mapElement(
        state.draft,
        id,
        (el) => el.copyWith(
          align: e.align,
          fontSize: e.fontSize,
          bold: e.bold,
          customText: e.customText,
          logoHeight: e.logoHeight,
          spacing: e.spacing,
        ),
      ),
    );
  }

  void _onAdd(ReceiptDesignerElementAdded e, _Emit emit) {
    final type = e.type;
    final el = ReceiptElement(
      id: _editor.genId(type.name),
      type: type,
      align: type.isFinancial ? ReceiptAlign.right : ReceiptAlign.center,
    );
    final rows = [
      ...state.draft.rows,
      ReceiptRow.single(_editor.genRowId(el.id), el),
    ];
    _mutate(emit, state.draft.copyWith(rows: rows), select: el.id);
  }

  void _onRemove(ReceiptDesignerElementRemoved e, _Emit emit) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          rows: _editor.removeElement(state.draft, e.id),
        ),
        selectedId: null,
        dirty: true,
      ),
    );
  }

  void _onMove(ReceiptDesignerElementMoved e, _Emit emit) {
    _mutateRows(
      emit,
      _editor.moveElement(
        state.draft,
        e.elementId,
        e.toRowId,
        e.toColumnIndex,
        toElementIndex: e.toElementIndex,
      ),
    );
  }

  void _onSpacing(ReceiptDesignerElementSpacingChanged e, _Emit emit) {
    final u = ReceiptSpacing.clamp(e.units);
    if (u == state.draft.elementSpacing) return;
    _mutate(emit, state.draft.copyWith(elementSpacing: u));
  }

  Future<void> _updateCompany(_Emit emit, CompanyReceiptConfig c) async {
    await _store.saveCompany(c);
    emit(state.copyWith(company: c));
  }

  Future<void> _removeCustomLogo(_Emit emit) async {
    if (state.company.logoPath.isEmpty) return;
    await _updateCompany(emit, state.company.copyWith(logoPath: ''));
  }

  Future<void> _onSave(ReceiptDesignerSaveRequested e, _Emit emit) async {
    final stored = await _store.save(state.draft);
    emit(state.copyWith(draft: stored, dirty: false));
  }

  Future<void> _onSaveDraft(
    ReceiptDesignerDraftSaveRequested e,
    _Emit emit,
  ) async {
    await _store.saveDraft(state.draft);
    emit(state.copyWith(dirty: false));
  }

  Future<void> _onActivate(
    ReceiptDesignerActivateRequested e,
    _Emit emit,
  ) async {
    await _store.activate(state.draft);
    emit(state.copyWith(dirty: false));
  }

  Future<void> _onReset(ReceiptDesignerResetRequested e, _Emit emit) async {
    await _store.resetToDefault();
    await _removeCustomLogo(emit);
    emit(
      state.copyWith(
        draft: ReceiptTemplate.defaultTemplate(width: state.draft.paperWidth),
        selectedId: null,
        dirty: false,
      ),
    );
  }

  void _mutateRows(_Emit emit, List<ReceiptRow>? rows) {
    if (rows == null) return;
    _mutate(emit, state.draft.copyWith(rows: rows));
  }

  void _mutate(_Emit emit, ReceiptTemplate t, {String? select}) {
    emit(
      state.copyWith(
        draft: t,
        dirty: true,
        selectedId: select ?? state.selectedId,
      ),
    );
  }
}
