part of '../../document_printing_imports.dart';

class DocumentPrintPrefs {
  DocumentPrintPrefs({
    required KeyValueStore kv,
    required String Function() companyKey,
  }) : _kv = kv,
       _companyKey = companyKey;

  final KeyValueStore _kv;
  final String Function() _companyKey;

  String get _ck => _companyKey().isEmpty ? 'default' : _companyKey();

  String _autoKey(PrintableDocumentType type) => 'dp_${_ck}_auto_${type.key}';

  String get _targetKey => 'dp_${_ck}_target';

  bool autoPrint(PrintableDocumentType type) {
    try {
      return _kv.read(_autoKey(type)) == '1';
    } catch (_) {
      return false;
    }
  }

  Future<bool> setAutoPrint(PrintableDocumentType type, bool enabled) =>
      _guard(() => _kv.write(_autoKey(type), enabled ? '1' : '0'));

  DocumentPrinterTarget? get target {
    try {
      return DocumentPrinterTarget.decode(_kv.read(_targetKey));
    } catch (_) {
      return null;
    }
  }

  Future<bool> setTarget(DocumentPrinterTarget? target) => _guard(
    () => target == null
        ? _kv.delete(_targetKey)
        : _kv.write(_targetKey, target.encode()),
  );

  Future<bool> _guard(Future<void> Function() op) async {
    try {
      await op();
      return true;
    } catch (_) {
      return false;
    }
  }
}
