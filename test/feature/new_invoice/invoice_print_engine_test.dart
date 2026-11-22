import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

const mm = PdfPageFormat.mm;

InvoiceDetailsModel invoice() => InvoiceDetailsModel(
      invoiceId: 7,
      invoiceNo: 10316,
      invoiceDate: DateTime(2026, 11, 19, 10, 45),
      invoiceTypeId: 1,
      customerName: 'Jane',
      totalValue: 9.25,
      totalDiscount: 0.25,
      finalValue: 9,
      currencySymbol: 'KWD',
      items: const [
        InvoiceDetailsItem(
          productArName: 'أرز',
          productEnName: 'Rice',
          quantity: 2,
          price: 3.5,
          totalValue: 7,
        ),
      ],
      payWays: const [
        InvoiceDetailsPayWay(
            localValue: 10, payWayName: 'نقدي', payWayEnName: 'Cash'),
      ],
    );

/// Designer + engine over one store (the real Save → print path).
class Harness {
  Harness() {
    store = ReceiptTemplateStore(
        kv: InMemoryKeyValueStore(), companyKey: () => 'acme');
    store.saveCompany(const CompanyReceiptConfig(name: 'ACME', phone: '1'));
    cubit = ReceiptDesignerCubit(store)..load();
    engine = InvoicePrintEngine(store);
  }

  late final ReceiptTemplateStore store;
  late final ReceiptDesignerCubit cubit;
  late final InvoicePrintEngine engine;

  /// Invoice Designer: choose [paper], Save.
  Future<void> designAndSave(ReceiptPaperWidth paper) async {
    cubit.setPaperWidth(paper);
    await cubit.save();
  }
}

/// Renders [job] through the print sheet's off-screen surface and captures it
/// at the paper's raster scale (what [InvoicePrintEngine.rasterize] does).
Future<ReceiptRaster> render(WidgetTester tester, ReceiptPrintJob job) async {
  final key = GlobalKey();
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Stack(children: [
        ReceiptPrintSurface(boundaryKey: key, job: job, isAr: false),
      ]),
    ),
  ));
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: job.paper.rasterScale);
    final bd = await image.toByteData(format: ui.ImageByteFormat.png);
    return ReceiptRaster(
      png: bd!.buffer.asUint8List(),
      widthPx: image.width,
      heightPx: image.height,
    );
  }))!;
}

int escPosWidthDots(List<int> bytes) {
  for (var i = 0; i + 5 < bytes.length; i++) {
    if (bytes[i] == 0x1D && bytes[i + 1] == 0x76 && bytes[i + 2] == 0x30) {
      return (bytes[i + 4] | (bytes[i + 5] << 8)) * 8;
    }
  }
  throw StateError('no raster block');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Scenarios A (58 mm), B (80 mm), C (A4) + reprint.
  for (final paper in [
    ReceiptPaperWidth.mm58,
    ReceiptPaperWidth.mm80,
    ReceiptPaperWidth.a4,
  ]) {
    testWidgets('designer ${paper.name} → print and reprint use ${paper.name}',
        (tester) async {
      final h = Harness();
      await h.designAndSave(paper);

      for (final attempt in ['print', 'reprint']) {
        final job = h.engine.prepare(invoice(), isAr: false);
        expect(job.paper, paper, reason: attempt);
        expect(job.document.widthDots, paper.dots, reason: attempt);

        final raster = await render(tester, job);
        expect(raster.widthPx, (paper.dots * paper.rasterScale).round());

        final pdf = (await tester.runAsync(
            () => InvoicePrintEngine.pdf(raster, paper)))!;
        expect(pdf.format.width, closeTo(paper.paperWidthMm * mm, 0.01));
        if (paper.isRoll) {
          // Content height (no A4 length, no extra white space).
          expect(pdf.format.height,
              closeTo(raster.heightPx / 8 * mm, 0.01));
          expect(pdf.format.marginLeft, 0);
          expect(pdf.pageCount, 1);
          expect(pdf.contentWidth, closeTo(paper.contentWidthMm * mm, 0.01));

          final bytes = (await tester.runAsync(
              () => InvoicePrintEngine.escPos(raster, job)))!;
          expect(escPosWidthDots(bytes), paper.dots);
        } else {
          expect(pdf.format.height, closeTo(PdfPageFormat.a4.height, 0.01));
          expect(pdf.format.marginTop, closeTo(10 * mm, 0.01));
          // A4 can never be sent to a thermal (ESC/POS) printer.
          final bytes = await tester
              .runAsync(() => InvoicePrintEngine.escPos(raster, job));
          expect(bytes, isNull);
          expect(tester.takeException(), isArgumentError);
        }
      }
      await h.cubit.close();
    });
  }

  testWidgets('scenario D: 80 → 58 mm change applies to the next print',
      (tester) async {
    final h = Harness();
    await h.designAndSave(ReceiptPaperWidth.mm80);
    final before = h.engine.prepare(invoice(), isAr: false);
    expect(before.paper, ReceiptPaperWidth.mm80);

    await h.designAndSave(ReceiptPaperWidth.mm58);
    // Prints and reprints (even of an older invoice) follow the CURRENT saved
    // design: templates are not snapshotted per invoice.
    final after = h.engine.prepare(invoice(), isAr: false);
    expect(after.paper, ReceiptPaperWidth.mm58);
    final raster = await render(tester, after);
    final pdf =
        (await tester.runAsync(() => InvoicePrintEngine.pdf(raster, after.paper)))!;
    expect(pdf.format.width, closeTo(58 * mm, 0.01));
    await h.cubit.close();
  });

  testWidgets('scenario E: preview shows exactly the generated document',
      (tester) async {
    // PdfPreview queries the printing plugin; answer like a device without
    // printing support.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('net.nfet.printing'),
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
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('net.nfet.printing'), null));
    final h = Harness();
    await h.designAndSave(ReceiptPaperWidth.mm80);
    final job = h.engine.prepare(invoice(), isAr: false);
    final raster = await render(tester, job);
    final pdf =
        (await tester.runAsync(() => InvoicePrintEngine.pdf(raster, job.paper)))!;

    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        home: ReceiptPrintPreviewScreen(
            pdf: pdf, fileName: 'invoice_10316', onPrint: () async {}),
      ),
    ));
    final preview = tester.widget<PdfPreview>(find.byType(PdfPreview));
    expect(preview.initialPageFormat, pdf.format);
    expect(preview.canChangePageFormat, isFalse);
    final shown =
        await tester.runAsync(() async => preview.build(PdfPageFormat.a4));
    expect(shown, same(pdf.bytes)); // whatever format the preview asks for

    // The print path lays out the same page.
    final printed = (await tester.runAsync(() =>
        InvoicePrintEngine.pdf(raster, job.paper, target: pdf.format)))!;
    expect(printed.format, pdf.format);
    expect(printed.pageCount, pdf.pageCount);
    await h.cubit.close();
  });
}
