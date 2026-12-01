import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';

import 'document_print_fakes.dart';

void main() {
  const type = PrintableDocumentType.vouchersMovementReport;

  test('automatic printing is off by default', () {
    expect(memoryPrefs().autoPrint(type), isFalse);
    expect(memoryPrefs().target, isNull);
  });

  test('settings are stored per company', () async {
    final kv = InMemoryKeyValueStore();
    final a = memoryPrefs(kv, 'a');
    final b = memoryPrefs(kv, 'b');
    await a.setAutoPrint(type, true);
    await a.setTarget(const DocumentPrinterTarget.builtIn());
    expect(a.autoPrint(type), isTrue);
    expect(b.autoPrint(type), isFalse);
    expect(b.target, isNull);
  });

  test('the receipt designer keys are left untouched', () async {
    final kv = InMemoryKeyValueStore();
    await kv.write('rt_acme_active', 'layout');
    await memoryPrefs(kv).setAutoPrint(type, true);
    expect(kv.read('rt_acme_active'), 'layout');
  });

  test('printer target round-trips', () {
    const targets = [
      DocumentPrinterTarget.builtIn(),
      DocumentPrinterTarget.system(),
      DocumentPrinterTarget.bluetooth(mac: '00:11', name: 'Desk | 2'),
    ];
    for (final t in targets) {
      expect(DocumentPrinterTarget.decode(t.encode()), t);
    }
    expect(DocumentPrinterTarget.decode('bluetooth||x'), isNull);
    expect(DocumentPrinterTarget.decode('garbage'), isNull);
  });

  test('clearing the printer forgets it', () async {
    final prefs = memoryPrefs();
    await prefs.setTarget(const DocumentPrinterTarget.system());
    await prefs.setTarget(null);
    expect(prefs.target, isNull);
  });

  test('a closed store never throws', () async {
    final prefs = memoryPrefs(ThrowingStore());
    expect(prefs.autoPrint(type), isFalse);
    expect(prefs.target, isNull);
    expect(await prefs.setAutoPrint(type, true), isFalse);
  });

  test('file names carry the document type and timestamp', () {
    expect(
      DocumentPrintJob.fileNameFor(type, DateTime(2026, 1, 2, 3, 4)),
      'vouchers_movement_report_20260102_0304',
    );
  });

  test('settings bloc reflects toggles and save failures', () async {
    final bloc = DocumentPrintSettingsBloc(memoryPrefs())
      ..add(const DocumentPrintSettingsLoaded())
      ..add(const DocumentAutoPrintToggled(type, true));
    await pumpEventQueue();
    expect(bloc.state.isAuto(type), isTrue);
    await bloc.close();

    final broken = DocumentPrintSettingsBloc(memoryPrefs(ThrowingStore()))
      ..add(const DocumentAutoPrintToggled(type, true));
    await pumpEventQueue();
    expect(broken.state.saveFailed, isTrue);
    await broken.close();
  });
}
