import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart'
    show PrinterBloc;
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';

import '../../helpers/pump_app.dart';
import 'document_print_fakes.dart';

void dropRegistration<T extends Object>(GetIt g) {
  if (g.isRegistered<T>()) g.unregister<T>();
}

void registerPrinting(GetIt g, FakePort port, DocumentPrintPrefs prefs) {
  dropRegistration<ReceiptTemplateStore>(g);
  dropRegistration<DocumentPrintBloc>(g);
  dropRegistration<DocumentPrintPrefs>(g);
  dropRegistration<BluetoothAccessGate>(g);
  dropRegistration<PrinterBloc>(g);
  g
    ..registerSingleton<ReceiptTemplateStore>(
      ReceiptTemplateStore(kv: InMemoryKeyValueStore(), companyKey: () => 'a')
        ..saveCompany(const CompanyReceiptConfig(name: 'ACME')),
    )
    ..registerSingleton<DocumentPrintPrefs>(prefs)
    ..registerSingleton<BluetoothAccessGate>(FakeAccess())
    ..registerFactory<DocumentPrintBloc>(
      () => DocumentPrintBloc(port: port, prefs: prefs, access: FakeAccess()),
    );
}

Future<void> settlePrinting(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

DocumentContext kitContext(ReceiptPaperWidth paper, {bool isAr = true}) =>
    DocumentContext(
      paper: paper,
      isAr: isAr,
      company: const CompanyReceiptConfig(name: 'ACME', phone: '555'),
      generatedAt: DateTime(2026, 11, 26, 9, 5),
    );

void layoutMatrix(
  String name,
  DocumentPrintJob Function(DocumentContext doc) build, {
  required String expectText,
}) {
  for (final paper in const [
    ReceiptPaperWidth.mm58,
    ReceiptPaperWidth.mm80,
    ReceiptPaperWidth.a4,
  ]) {
    for (final lang in const ['ar', 'en']) {
      testWidgets('$name ${paper.label} $lang renders cleanly', (tester) async {
        final job = build(kitContext(paper, isAr: lang == 'ar'));
        await pumpApp(
          tester,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(child: job.build()),
          ),
          locale: Locale(lang),
          size: const Size(1600, 1200),
        );
        expect(takeLayoutErrors(tester), isEmpty);
        expect(
          tester.getSize(find.byType(DocumentPage)).width,
          paper.dots.toDouble(),
        );
        expect(find.textContaining(expectText), findsWidgets);
      });
    }
  }
}

void screenPrintChecks(
  String name,
  PrintableDocumentType type,
  Widget Function(bool autoPrint) screen, {
  void Function(GetIt g)? register,
  Size size = const Size(412, 915),
}) {
  group('$name screen printing', () {
    late FakePort port;
    late DocumentPrintPrefs prefs;

    setUp(() {
      port = FakePort();
      prefs = memoryPrefs();
    });

    Future<void> open(WidgetTester tester, bool autoPrint) async {
      await pumpApp(
        tester,
        screen(autoPrint),
        size: size,
        registerDependencies: (g) {
          registerPrinting(g, port, prefs);
          register?.call(g);
        },
      );
      await settlePrinting(tester);
    }

    testWidgets('shows share and print actions without overflow', (t) async {
      await open(t, false);
      expect(takeLayoutErrors(t), isEmpty);
      expect(
        find.byKey(const ValueKey('document_share_action')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('document_print_action')),
        findsOneWidget,
      );
    });

    testWidgets('auto print disabled never prints', (t) async {
      await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
      await open(t, true);
      expect(port.thermalMacs, isEmpty);
    });

    testWidgets('auto print enabled prints exactly once', (t) async {
      await prefs.setAutoPrint(type, true);
      await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
      await open(t, true);
      await settlePrinting(t);
      expect(port.thermalMacs, ['AA']);
    });

    testWidgets('re-opening without generation does not print', (t) async {
      await prefs.setAutoPrint(type, true);
      await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
      await open(t, false);
      expect(port.thermalMacs, isEmpty);
    });

    testWidgets('share produces one PDF', (t) async {
      await open(t, false);
      await t.tap(find.byKey(const ValueKey('document_share_action')));
      await settlePrinting(t);
      expect(port.shares, 1);
    });
  });
}
