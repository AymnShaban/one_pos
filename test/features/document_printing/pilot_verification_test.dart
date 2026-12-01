import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_print_job.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/widgets/voucher_movement_card.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart'
    show PrinterDataSource, ReceiptRaster;

import '../../helpers/pump_app.dart';
import 'vouchers_movement_document_test.dart'
    show voucherItem, report, filters, ctx;

Uint8List stripedPng(int width, int height) {
  final image = img.Image(width: width, height: height, numChannels: 3);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  for (var y = 0; y < height; y += 40) {
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: width - 1,
      y2: y + 20,
      color: img.ColorRgb8(0, 0, 0),
    );
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('voucher card responsive layout', () {
    for (final size in const [Size(320, 568), Size(360, 800), Size(412, 915)]) {
      for (final lang in const ['ar', 'en']) {
        testWidgets('${size.width.toInt()} $lang long name and amount fit', (
          tester,
        ) async {
          final item = voucherItem(
            1,
            entryType: 21,
            balance: 987654321987.125,
            arName: 'سند صرف نقدي لمصروفات الصيانة الدورية للفروع الرئيسية',
            enName:
                'Cash payment voucher for periodic maintenance of main branches',
          );
          await pumpApp(
            tester,
            Scaffold(
              body: ListView(children: [VoucherMovementCard(item: item)]),
            ),
            locale: Locale(lang),
            size: size,
          );
          expect(takeLayoutErrors(tester), isEmpty);
          expect(find.textContaining('987,654,321,987.125'), findsOneWidget);
        });
      }
    }
  });

  group('A4 page numbering', () {
    test('multi-page A4 output is split and numbered', () async {
      const w = 1520;
      const h = 6000;
      final pdf = await DocumentPdfBuilder.buildSync(
        stripedPng(w, h),
        w,
        h,
        ReceiptPaperWidth.a4,
      );
      expect(pdf.pageCount, greaterThan(1));
      expect(
        DocumentPdfBuilder.pageLabel(2, pdf.pageCount),
        '2 / ${pdf.pageCount}',
      );
      expect(pdf.format.width, closeTo(210 * 72 / 25.4, 0.5));
    });

    test('short A4 output is a single numbered page', () async {
      final pdf = await DocumentPdfBuilder.buildSync(
        stripedPng(1520, 400),
        1520,
        400,
        ReceiptPaperWidth.a4,
      );
      expect(pdf.pageCount, 1);
    });

    test('thermal rolls still use one continuous page', () async {
      final port = PrinterDocumentOutputPort(_UnusedPrinter());
      final raster = ReceiptRaster(
        png: stripedPng(576, 9000),
        widthPx: 576,
        heightPx: 9000,
      );
      final roll = await port.pdf(raster, ReceiptPaperWidth.mm80);
      expect(roll.pageCount, 1);
      final a4 = await port.pdf(
        ReceiptRaster(
          png: stripedPng(1520, 6000),
          widthPx: 1520,
          heightPx: 6000,
        ),
        ReceiptPaperWidth.a4,
      );
      expect(a4.pageCount, greaterThan(1));
    });
  });

  group('header period labelling', () {
    testWidgets(
      'print shows the selected period and the voucher dates separately',
      (tester) async {
        final job = VouchersMovementPrintJob.build(
          ctx(ReceiptPaperWidth.mm80, isAr: false),
          report: report(3),
          filters: filters,
        );
        await pumpApp(tester, SingleChildScrollView(child: job.build()));
        expect(find.textContaining('Period: '), findsOneWidget);
        expect(find.textContaining('01-01-2026 - 31-03-2026'), findsOneWidget);
        expect(find.text('Voucher dates'), findsOneWidget);
        expect(find.text('01-03-2026 - 03-03-2026'), findsOneWidget);
      },
    );
  });

  group('isolation from POS invoice printing', () {
    List<File> dartFiles(String dir) => Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

    test(
      'invoice and receipt designer code never depends on document printing',
      () {
        for (final f in [
          ...dartFiles('lib/features/new_invoice'),
          ...dartFiles('lib/features/receipt_designer'),
        ]) {
          expect(
            f.readAsStringSync(),
            isNot(contains('document_printing')),
            reason: f.path,
          );
        }
      },
    );

    test('invoice details still uses the original invoice print sheet', () {
      final src = File(
        'lib/features/new_invoice/presentation/screens/invoice_details_screen.dart',
      ).readAsStringSync();
      expect(src, contains('PrintReceiptSheet(invoice: invoice)'));
      expect(src, contains('InvoicePdfActions.share('));
    });

    test('document prefs never touch receipt designer keys', () {
      final src = File(
        'lib/features/document_printing/data/datasources/document_print_prefs.dart',
      ).readAsStringSync();
      expect(src, isNot(contains("'rt_")));
      expect(src, isNot(contains("'rc_")));
    });
  });
}

class _UnusedPrinter implements PrinterDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
