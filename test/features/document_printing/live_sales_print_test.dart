import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource, BranchModel, SalesBranchBloc;
import 'package:one_pos/features/main_reports/live_sales_report/live_sales_report_imports.dart';
import 'package:one_pos/features/main_reports/shared/data/datasources/reports_data_source.dart';
import 'package:one_pos/features/main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart'
    show PrinterBloc;
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';

import '../../helpers/pump_app.dart';
import 'document_print_fakes.dart';
import 'vouchers_movement_document_test.dart' show ctx;

SalesMovementsReportPage page(String header, int rows) =>
    SalesMovementsReportPage(
      cardHeaderText: header,
      sumFinalValue: '1,500.250',
      sumBliCost: '1,000.000',
      sumProfit: '500.250',
      sumQty: '12.000',
      sumProfitRatio: '33.35%',
      paymentMethods: 'نقدي: 1,000.250\nشبكة: 500.000',
      rows: List.generate(
        rows,
        (i) => SalesMovementsReportRow(
          blNo: '${5000 + i}',
          qty: '1.000',
          finalValue: '125.021',
        ),
      ),
    );

final filters = LiveSalesPrintJob.filters(
  fromDate: DateTime(2026, 11, 26),
  toDate: DateTime(2026, 11, 26),
  branches: const ['الفرع الرئيسي'],
  sellers: const [],
  branchCurrency: false,
  weight: true,
);

class _Ds extends Fake implements MainReportsDataSource {
  int calls = 0;
  @override
  Future<Either<Failure, SalesMovementsReportResponse>> getLiveSalesReport(
    SalesMovementsReportRequest request,
  ) async {
    calls++;
    return Right(
      SalesMovementsReportResponse(pages: [page('الفرع الرئيسي', 3)]),
    );
  }
}

class _Lookups extends Fake implements ReportsLookupDataSource {
  @override
  Future<Either<Failure, List<DelegateModel>>> getDelegates({
    String search = '',
    bool forceRefresh = false,
  }) async => const Right([DelegateModel(empId: 1, empName: 'سالم')]);
}

class _Branches implements BranchDataSource {
  @override
  Future<Either<Failure, List<BranchModel>>> getBranches() async =>
      const Right([
        BranchModel(
          branchId: 1,
          branchArName: 'الفرع الرئيسي',
          branchEnName: 'Main branch',
        ),
      ]);
}

void drop<T extends Object>(GetIt g) {
  if (g.isRegistered<T>()) g.unregister<T>();
}

void main() {
  group('data accuracy', () {
    test('grand totals are the screen summary cards', () {
      final data = LiveSalesDocumentData.from([
        page('A', 2),
        page('B', 1),
      ], filters: filters);
      final byLabel = {for (final e in data.totals) e.label: e.value};
      expect(byLabel['live_sales_report.total_value'.tr()], '3,000.500');
      expect(byLabel['live_sales_report.total_profit'.tr()], '1,000.500');
      expect(data.totals.length, 6);
      expect(data.invoiceCount, 3);
    });

    test('sections keep server values, seller headers and payment methods', () {
      final data = LiveSalesDocumentData.from(
        [page('A', 1)],
        filters: filters,
        sellerHeaders: const ['سالم'],
      );
      final s = data.sections.single;
      expect(s.title, 'سالم');
      expect(s.rows.single, ['5000', '1.000', '125.021']);
      expect(s.payments.map((p) => p.value), ['1,000.250', '500.000']);
      expect(s.stats.first.value, '1,500.250');
    });

    test('pages without header or rows are not printed as sections', () {
      final data = LiveSalesDocumentData.from([
        page('', 0),
        page('A', 0),
      ], filters: filters);
      expect(data.sections.length, 1);
      expect(data.isEmpty, isTrue);
    });

    test('filters list the selected branch and options', () {
      expect(filters.entries.first.value, 'الفرع الرئيسي');
      expect(filters.period, '26-11-2026 - 26-11-2026');
    });
  });

  group('layout', () {
    for (final paper in const [
      ReceiptPaperWidth.mm58,
      ReceiptPaperWidth.mm80,
      ReceiptPaperWidth.a4,
    ]) {
      for (final lang in const ['ar', 'en']) {
        testWidgets('${paper.label} $lang', (tester) async {
          final job = LiveSalesPrintJob.build(
            ctx(paper, isAr: lang == 'ar'),
            items: [
              page('الفرع الرئيسي للشركة العامة للتجارة', 60),
              page('B', 2),
            ],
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
          expect(
            tester.getSize(find.byType(DocumentPage)).width,
            paper.dots.toDouble(),
          );
          expect(find.text('3,000.500'), findsOneWidget);
        });
      }
    }
  });

  group('results sheet', () {
    late FakePort port;
    late DocumentPrintPrefs prefs;
    late _Ds ds;

    void register(GetIt g) {
      drop<ReceiptTemplateStore>(g);
      drop<DocumentPrintBloc>(g);
      drop<DocumentPrintPrefs>(g);
      drop<BluetoothAccessGate>(g);
      drop<PrinterBloc>(g);
      drop<SalesBranchBloc>(g);
      drop<LiveSalesReportBloc>(g);
      drop<DelegateBloc>(g);
      g
        ..registerSingleton<ReceiptTemplateStore>(
          ReceiptTemplateStore(
            kv: InMemoryKeyValueStore(),
            companyKey: () => 'a',
          ),
        )
        ..registerSingleton<DocumentPrintPrefs>(prefs)
        ..registerSingleton<BluetoothAccessGate>(FakeAccess())
        ..registerFactory<DocumentPrintBloc>(
          () =>
              DocumentPrintBloc(port: port, prefs: prefs, access: FakeAccess()),
        )
        ..registerFactory<SalesBranchBloc>(
          () => SalesBranchBloc(dataSource: _Branches()),
        )
        ..registerFactory<DelegateBloc>(
          () => DelegateBloc(dataSource: _Lookups()),
        )
        ..registerFactory<LiveSalesReportBloc>(
          () => LiveSalesReportBloc(dataSource: ds),
        );
    }

    setUp(() {
      port = FakePort();
      prefs = memoryPrefs();
      ds = _Ds();
    });

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> generate(WidgetTester tester) async {
      await pumpApp(
        tester,
        const LiveSalesReportScreen(),
        registerDependencies: register,
        size: const Size(800, 1280),
      );
      await settle(tester);
      expect(
        port.thermalMacs,
        isEmpty,
        reason: 'opening the report must not print',
      );
      await tester.tap(find.text('Main branch').first);
      await settle(tester);
      final preview = find.text('live_sales_report.preview'.tr());
      await tester.ensureVisible(preview);
      await tester.tap(preview);
      await settle(tester);
    }

    testWidgets('results sheet offers share and print', (tester) async {
      await generate(tester);
      expect(ds.calls, 1);
      expect(
        find.byKey(const ValueKey('document_share_action')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('document_print_action')),
        findsOneWidget,
      );
      expect(port.thermalMacs, isEmpty);
    });

    testWidgets('auto print enabled prints once after preview', (tester) async {
      await prefs.setAutoPrint(PrintableDocumentType.liveSalesReport, true);
      await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
      await generate(tester);
      await settle(tester);
      expect(port.thermalMacs, ['AA']);
    });

    testWidgets('share from the sheet shares one PDF', (tester) async {
      await generate(tester);
      await tester.tap(find.byKey(const ValueKey('document_share_action')));
      await settle(tester);
      expect(port.shares, 1);
    });
  });
}
