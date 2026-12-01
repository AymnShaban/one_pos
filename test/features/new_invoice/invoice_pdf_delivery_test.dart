import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:pdf/pdf.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _printing = MethodChannel('net.nfet.printing');

List<({double w, double h})> mediaBoxesMm(Uint8List pdf) {
  final re = RegExp(r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]');
  return [
    for (final m in re.allMatches(String.fromCharCodes(pdf)))
      (
        w: double.parse(m.group(1)!) / PdfPageFormat.mm,
        h: double.parse(m.group(2)!) / PdfPageFormat.mm,
      ),
  ];
}

InvoiceDetailsModel _invoice() => InvoiceDetailsModel(
  invoiceId: 7,
  invoiceNo: 42,
  invoiceDate: DateTime(2026, 11, 20, 10, 30),
  invoiceTypeId: 1,
  customerName: 'Jane',
  totalValue: 9,
  finalValue: 9,
  currencySymbol: 'KWD',
  items: const [
    InvoiceDetailsItem(
      productArName: 'أرز',
      productEnName: 'Rice',
      quantity: 2,
      price: 4.5,
      totalValue: 9,
    ),
  ],
  payWays: const [],
);

class _DetailsDataSource implements NewInvoiceDataSource {
  @override
  Future<Either<Failure, InvoiceDetailsModel>> getInvoiceForEdit({
    required int invoiceId,
    required int invoiceNo,
  }) async => Right(_invoice());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoPrinterDataSource implements PrinterDataSource {
  @override
  String? get connectedMac => null;

  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async =>
      const Right([]);
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future.value(const Right<Failure, bool>(false));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> printingCalls;
  Object? shareError;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    printingCalls = [];
    shareError = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_printing, (call) async {
          printingCalls.add(call);
          if (call.method == 'sharePdf' && shareError != null) {
            throw PlatformException(code: 'share', message: '$shareError');
          }
          return call.method == 'printingInfo' ? <String, dynamic>{} : 1;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_printing, null);
    await GetIt.I.reset();
  });

  Future<void> saveDesign(ReceiptPaperWidth paper) async {
    final store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'acme',
    );
    await store.saveCompany(const CompanyReceiptConfig(name: 'ACME'));
    await store.save(ReceiptTemplate.defaultTemplate(width: paper));
    GetIt.I.registerSingleton<ReceiptTemplateStore>(store);
  }

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(420, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translation',
          fallbackLocale: const Locale('en'),
          startLocale: const Locale('en'),
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: home,
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
  }

  Future<void> runUntil(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 400 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(done(), isTrue, reason: "operation did not complete");
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Uint8List sharedPdf() {
    final call = printingCalls.lastWhere((c) => c.method == 'sharePdf');
    return (call.arguments as Map)['doc'] as Uint8List;
  }

  Widget sheet() => Scaffold(
    body: BlocProvider(
      create: (_) => PrinterBloc(dataSource: _NoPrinterDataSource()),
      child: PrintReceiptSheet(invoice: _invoice()),
    ),
  );

  for (final (paper, widthMm) in [
    (ReceiptPaperWidth.mm58, 58.0),
    (ReceiptPaperWidth.mm80, 80.0),
    (ReceiptPaperWidth.a4, 210.0),
  ]) {
    group('${paper.name}: every delivery is a $widthMm mm PDF', () {
      testWidgets('invoice details Share button shares the real PDF', (
        tester,
      ) async {
        await saveDesign(paper);
        GetIt.I.registerFactory<InvoiceDetailsBloc>(
          () => InvoiceDetailsBloc(dataSource: _DetailsDataSource()),
        );
        await pumpApp(
          tester,
          const InvoiceDetailsScreen(invoiceId: 7, invoiceNo: 42),
        );
        tester.takeException();

        await tester.tap(find.byKey(const ValueKey('invoice_details_share')));
        await runUntil(
          tester,
          () => printingCalls.any((c) => c.method == 'sharePdf'),
        );

        final call = printingCalls.lastWhere((c) => c.method == 'sharePdf');
        expect((call.arguments as Map)['name'], 'invoice_42.pdf');
        final pdf = sharedPdf();
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
        final boxes = mediaBoxesMm(pdf);
        expect(boxes, isNotEmpty);
        for (final b in boxes) {
          expect(b.w, closeTo(widthMm, 0.01));
          if (!paper.isRoll) expect(b.h, closeTo(297, 0.01));
        }
        expect(find.byKey(const ValueKey('app_loading_dialog')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Save PDF writes the same-size PDF; Share = Save = Print', (
        tester,
      ) async {
        await saveDesign(paper);
        final dir = Directory.systemTemp.createTempSync('invoice_pdf');
        addTearDown(() => dir.deleteSync(recursive: true));
        Uint8List? saved;
        String? savedName;
        InvoicePrintEngine.saveFileImpl = (name, bytes) async {
          savedName = name;
          saved = bytes;
          return '${dir.path}/$name';
        };
        await pumpApp(tester, sheet());

        await tester.tap(find.byKey(const ValueKey('print_sheet_save')));
        await runUntil(
          tester,
          () => find.text('Invoice PDF saved').evaluate().isNotEmpty,
        );
        expect(savedName, 'invoice_42.pdf');
        expect(find.text('Invoice PDF saved'), findsOneWidget);
        final onDisk = File('${dir.path}/invoice_42.pdf').readAsBytesSync();
        expect(onDisk, saved);
        expect(mediaBoxesMm(onDisk).first.w, closeTo(widthMm, 0.01));

        await tester.tap(find.byKey(const ValueKey('print_sheet_share')));
        await runUntil(
          tester,
          () => printingCalls.any((c) => c.method == 'sharePdf'),
        );
        expect(mediaBoxesMm(sharedPdf()), mediaBoxesMm(saved!));

        await tester.tap(find.byKey(const ValueKey('print_sheet_pdf')));
        await runUntil(
          tester,
          () => printingCalls.any((c) => c.method == 'printPdf'),
        );
        final args =
            printingCalls.lastWhere((c) => c.method == 'printPdf').arguments
                as Map;
        expect(
          (args['width'] as double) / PdfPageFormat.mm,
          closeTo(widthMm, 0.01),
        );
        expect(
          (args['height'] as double) / PdfPageFormat.mm,
          closeTo(mediaBoxesMm(saved!).first.h, 0.01),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('cancelling Save is handled (no crash, user informed)', (
    tester,
  ) async {
    await saveDesign(ReceiptPaperWidth.mm80);
    var asked = false;
    InvoicePrintEngine.saveFileImpl = (_, __) async {
      asked = true;
      return null;
    };
    await pumpApp(tester, sheet());
    await tester.tap(find.byKey(const ValueKey('print_sheet_save')));
    await runUntil(
      tester,
      () => find.text('Save cancelled').evaluate().isNotEmpty,
    );
    expect(asked, isTrue);
    expect(find.text('Save cancelled'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failing Save shows an error instead of crashing', (
    tester,
  ) async {
    await saveDesign(ReceiptPaperWidth.mm80);
    var asked = false;
    InvoicePrintEngine.saveFileImpl = (_, __) async {
      asked = true;
      throw PlatformException(code: 'invalid_format_type');
    };
    await pumpApp(tester, sheet());
    await tester.tap(find.byKey(const ValueKey('print_sheet_save')));
    await runUntil(
      tester,
      () => find.text('Could not save the PDF').evaluate().isNotEmpty,
    );
    expect(asked, isTrue);
    expect(find.text('Could not save the PDF'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failing share sheet shows an error instead of crashing', (
    tester,
  ) async {
    await saveDesign(ReceiptPaperWidth.mm58);
    shareError = 'no activity';
    await pumpApp(tester, sheet());
    await tester.tap(find.byKey(const ValueKey('print_sheet_share')));
    await runUntil(
      tester,
      () => find.text('Could not open sharing').evaluate().isNotEmpty,
    );
    expect(find.text('Could not open sharing'), findsOneWidget);
    expect(find.byKey(const ValueKey('app_loading_dialog')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
