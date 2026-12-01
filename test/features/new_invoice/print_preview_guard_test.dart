import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _channel = MethodChannel('net.nfet.printing');

Future<ReceiptPdf> _tinyPdf() async {
  final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('x')));
  return (
    bytes: await doc.save(),
    format: PdfPageFormat.roll80,
    pageCount: 1,
    contentWidth: 72 * PdfPageFormat.mm,
  );
}

Future<void> _pump(WidgetTester tester, Future<void> Function() onPrint) async {
  final pdf = (await tester.runAsync(_tinyPdf))!;
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        home: ReceiptPrintPreviewScreen(
          pdf: pdf,
          fileName: 'invoice_1',
          onPrint: onPrint,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (call) async => call.method == 'printingInfo'
              ? <String, dynamic>{
                  'directPrint': false,
                  'dynamicLayout': false,
                  'canPrint': false,
                  'canConvertHtml': false,
                  'canShare': false,
                  'canRaster': false,
                  'canListPrinters': false,
                }
              : null,
        );
  });
  tearDown(
    () => TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null),
  );

  testWidgets('double tap opens ONE print; the action shows progress', (
    tester,
  ) async {
    var calls = 0;
    final gate = Completer<void>();
    await _pump(tester, () {
      calls++;
      return gate.future;
    });

    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pump();
    expect(
      find.byIcon(Icons.print_outlined),
      findsNothing,
      reason: 'the print action shows a spinner while running',
    );
    final action = find.byType(CircularProgressIndicator).last;
    await tester.tap(action, warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);

    gate.complete();
    await tester.pump();
    expect(
      find.byIcon(Icons.print_outlined),
      findsOneWidget,
      reason: 'released after the dialog closes',
    );
    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('a failing print is reported and the guard is released', (
    tester,
  ) async {
    var calls = 0;
    await _pump(tester, () async {
      calls++;
      throw StateError('printer unavailable');
    });

    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('printing.print_failed'), findsOneWidget);

    final message = tester.getRect(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    final printAction = tester.getRect(find.byIcon(Icons.print_outlined));
    expect(message.overlaps(printAction), isFalse);
    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pump();
    expect(calls, 2, reason: 'not stuck after a failure');
  });

  testWidgets('two previews do not share the guard', (tester) async {
    final gate = Completer<void>();
    var first = 0, second = 0;
    await _pump(tester, () {
      first++;
      return gate.future;
    });
    await tester.tap(find.byIcon(Icons.print_outlined));
    await tester.pump();

    final pdf = (await tester.runAsync(_tinyPdf))!;
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptPrintPreviewScreen(
          pdf: pdf,
          fileName: 'invoice_2',
          onPrint: () async => second++,
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.byIcon(Icons.print_outlined).last);
    await tester.pump();
    expect(first, 1);
    expect(second, 1, reason: 'a static flag used to block this');
    gate.complete();
    await tester.pump();
  });
}
