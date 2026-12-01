part of '../../../document_printing_imports.dart';

sealed class DocumentPrintSettingsEvent {
  const DocumentPrintSettingsEvent();
}

class DocumentPrintSettingsLoaded extends DocumentPrintSettingsEvent {
  const DocumentPrintSettingsLoaded();
}

class DocumentAutoPrintToggled extends DocumentPrintSettingsEvent {
  const DocumentAutoPrintToggled(this.type, this.enabled);

  final PrintableDocumentType type;

  final bool enabled;
}

class DocumentPrinterTargetCleared extends DocumentPrintSettingsEvent {
  const DocumentPrinterTargetCleared();
}

class DocumentPrintSettingsState extends Equatable {
  const DocumentPrintSettingsState({
    this.autoPrint = const {},
    this.target,
    this.saveFailed = false,
  });

  final Map<PrintableDocumentType, bool> autoPrint;

  final DocumentPrinterTarget? target;

  final bool saveFailed;

  bool isAuto(PrintableDocumentType type) => autoPrint[type] ?? false;

  @override
  List<Object?> get props => [autoPrint, target, saveFailed];
}

class DocumentPrintSettingsBloc
    extends Bloc<DocumentPrintSettingsEvent, DocumentPrintSettingsState> {
  DocumentPrintSettingsBloc(this._prefs)
    : super(const DocumentPrintSettingsState()) {
    on<DocumentPrintSettingsLoaded>((_, emit) => emit(_read()));
    on<DocumentAutoPrintToggled>(_onToggle);
    on<DocumentPrinterTargetCleared>(_onClear);
  }

  final DocumentPrintPrefs _prefs;

  DocumentPrintSettingsState _read({bool saveFailed = false}) =>
      DocumentPrintSettingsState(
        autoPrint: {
          for (final t in PrintableDocumentType.values) t: _prefs.autoPrint(t),
        },
        target: _prefs.target,
        saveFailed: saveFailed,
      );

  Future<void> _onToggle(
    DocumentAutoPrintToggled event,
    Emitter<DocumentPrintSettingsState> emit,
  ) async {
    final ok = await _prefs.setAutoPrint(event.type, event.enabled);
    emit(_read(saveFailed: !ok));
  }

  Future<void> _onClear(
    DocumentPrinterTargetCleared event,
    Emitter<DocumentPrintSettingsState> emit,
  ) async {
    final ok = await _prefs.setTarget(null);
    emit(_read(saveFailed: !ok));
  }
}
