import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_a4_document.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_document_data.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_filters.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_print_job.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/presentation/printing/vouchers_movement_thermal_document.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/receipts_and_payments_movement_report_import.dart';

import '../../helpers/pump_app.dart';

EtMovementItem voucherItem(
  int i, {
  int entryType = 11,
  double balance = 150,
  String arName = 'سند قبض نقدي',
  String enName = 'Cash receipt',
  String? account,
}) => EtMovementItem(
  etDate: DateTime(2026, 3, 1 + i % 27),
  etType: 'قبض',
  enType: 'Receipt',
  acName: account ?? 'شركة الأمل للتجارة العامة والمقاولات $i',
  balance: balance,
  chkNum: i.isEven ? 'CHK-$i' : null,
  empName: 'أحمد',
  frmNum: 1,
  etNumber: 1000 + i,
  arName: arName,
  enName: enName,
  isPost: i.isEven,
  entryType: entryType,
  currencyID: 1,
  rate: 1,
  notes: i == 0 ? 'ملاحظة طويلة جداً تتكرر ' * 6 : null,
);

EtMovementReportResponseModel report(int count) =>
    EtMovementReportResponseModel(
      data: List.generate(
        count,
        (i) => voucherItem(
          i,
          entryType: i.isEven ? 11 : 21,
          balance: 1234567.5 + i,
        ),
      ),
      totalReceipt: 98765432.125,
      totalPayment: 1234.5,
    );

final filters = VouchersMovementFilterSnapshot(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 3, 31),
  entries: const [
    DocumentFilterEntry(label: 'Branch', value: 'الفرع الرئيسي'),
    DocumentFilterEntry(label: 'Order By', value: 'By Date'),
  ],
);

DocumentContext ctx(ReceiptPaperWidth paper, {bool isAr = true}) =>
    DocumentContext(
      paper: paper,
      isAr: isAr,
      company: const CompanyReceiptConfig(
        name: 'ACME',
        phone: '555',
        taxNumber: '3001',
      ),
      generatedAt: DateTime(2026, 11, 26, 9, 5),
    );

void main() {
  group('data accuracy', () {
    test('totals and net use the report values and the screen formula', () {
      final data = VouchersMovementDocumentData.from(
        report(3),
        filters,
        isAr: true,
      );
      expect(data.totalReceipt, '98,765,432.125');
      expect(data.totalPayment, '1,234.500');
      expect(data.net, '+98,764,197.625');
      expect(data.count, 3);
      expect(data.period, '01-01-2026 - 31-03-2026');
      expect(data.activity, '01-03-2026 - 03-03-2026');
      expect(data.filters, filters.entries);
    });

    test('each line matches the on-screen card amount and type', () {
      final r = report(2);
      final data = VouchersMovementDocumentData.from(r, filters, isAr: true);
      expect(data.lines[0].signedAmount, r.data[0].signedAmountText);
      expect(data.lines[0].signedAmount, '+1,234,567.500');
      expect(data.lines[1].signedAmount, '-1,234,568.500');
      expect(data.lines[0].isReceipt, isTrue);
      expect(data.lines[1].isReceipt, isFalse);
      expect(data.lines[0].number, '1000');
    });

    test('negative net keeps the minus sign', () {
      final data = VouchersMovementDocumentData.from(
        const EtMovementReportResponseModel(
          data: [],
          totalReceipt: 10,
          totalPayment: 25.5,
        ),
        filters,
        isAr: true,
      );
      expect(data.net, '-15.500');
      expect(data.isEmpty, isTrue);
    });

    test('empty report is marked so it is never auto-printed', () {
      final job = VouchersMovementPrintJob.build(
        ctx(ReceiptPaperWidth.mm80),
        report: report(0),
        filters: filters,
      );
      expect(job.isEmpty, isTrue);
      expect(job.fileName, startsWith('vouchers_movement_report_'));
    });

    test(
      'thermal paper uses the thermal template and A4 the page template',
      () {
        DocumentPrintJob job(ReceiptPaperWidth p) =>
            VouchersMovementPrintJob.build(
              ctx(p),
              report: report(1),
              filters: filters,
            );
        expect(
          job(ReceiptPaperWidth.mm58).build(),
          isA<VouchersMovementThermalDocument>(),
        );
        expect(
          job(ReceiptPaperWidth.mm80).build(),
          isA<VouchersMovementThermalDocument>(),
        );
        expect(
          job(ReceiptPaperWidth.a4).build(),
          isA<VouchersMovementA4Document>(),
        );
      },
    );
  });

  group('localization', () {
    test('voucher type follows the app language', () {
      final r = report(1);
      final ar = VouchersMovementDocumentData.from(r, filters, isAr: true);
      final en = VouchersMovementDocumentData.from(r, filters, isAr: false);
      expect(ar.lines.single.type, 'سند قبض نقدي');
      expect(en.lines.single.type, 'Cash receipt');
      expect(r.data.single.typeName(false), 'Cash receipt');
    });

    test('English falls back to the Arabic name when none is sent', () {
      final item = voucherItem(0, enName: ' ');
      expect(item.typeName(false), item.arName);
    });

    test('selected period and voucher dates are different values', () {
      final r = EtMovementReportResponseModel(
        data: [voucherItem(4), voucherItem(9)],
        totalReceipt: 0,
        totalPayment: 0,
      );
      final data = VouchersMovementDocumentData.from(r, filters, isAr: true);
      expect(data.period, '01-01-2026 - 31-03-2026');
      expect(data.activity, '05-03-2026 - 10-03-2026');
    });
  });

  group('layout', () {
    for (final paper in ReceiptPaperWidth.values) {
      for (final lang in const ['ar', 'en']) {
        testWidgets('${paper.label} $lang renders without overflow', (
          tester,
        ) async {
          final doc = ctx(paper, isAr: lang == 'ar');
          final job = VouchersMovementPrintJob.build(
            doc,
            report: report(40),
            filters: filters,
          );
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
          final page = tester.getSize(find.byType(DocumentPage));
          expect(page.width, paper.dots.toDouble());
          final dir = tester.widget<Directionality>(
            find
                .descendant(
                  of: find.byType(DocumentPage),
                  matching: find.byType(Directionality),
                )
                .first,
          );
          expect(
            dir.textDirection,
            lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(find.textContaining('98,765,432.125'), findsWidgets);
          expect(find.text('ACME'), findsOneWidget);
          expect(find.text('الفرع الرئيسي'), findsOneWidget);
        });
      }
    }

    testWidgets('long report renders every record on 58mm', (tester) async {
      final job = VouchersMovementPrintJob.build(
        ctx(ReceiptPaperWidth.mm58),
        report: report(300),
        filters: filters,
      );
      await pumpApp(
        tester,
        SingleChildScrollView(child: job.build()),
        locale: const Locale('ar'),
      );
      expect(takeLayoutErrors(tester), isEmpty);
      expect(find.text('سند قبض نقدي  #1299'), findsOneWidget);
    });

    testWidgets('empty report shows the no-records note', (tester) async {
      final job = VouchersMovementPrintJob.build(
        ctx(ReceiptPaperWidth.mm80, isAr: false),
        report: report(0),
        filters: filters,
      );
      await pumpApp(tester, SingleChildScrollView(child: job.build()));
      expect(takeLayoutErrors(tester), isEmpty);
      expect(find.text('No records for the selected filters'), findsOneWidget);
    });
  });
}
