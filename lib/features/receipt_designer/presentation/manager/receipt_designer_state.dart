part of 'receipt_designer_bloc.dart';

class ReceiptDesignerState {
  final ReceiptTemplate draft;
  final CompanyReceiptConfig company;
  final String? selectedId;
  final bool dirty;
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
