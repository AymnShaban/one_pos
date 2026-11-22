import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_branding.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_document.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_layout_log.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/template_receipt_view.dart';

// ───────────────────────── fixtures ─────────────────────────

InvoiceDetailsModel invoice({String currency = 'KWD'}) => InvoiceDetailsModel(
  invoiceId: 7,
  invoiceNo: 10316,
  invoiceDate: DateTime(2026, 11, 19, 10, 45),
  invoiceTypeId: 1,
  customerName: 'Jane',
  customerPhone: '0500000000',
  deliveryAddress: 'Main Street',
  orderStatus: 'Delivered',
  createdBy: 'Ahmed',
  companyBranchName: 'Main',
  totalValue: 9.25,
  totalDiscount: 0.25,
  finalValue: 9,
  currencySymbol: currency,
  items: const [
    InvoiceDetailsItem(
      productArName: 'أرز',
      productEnName: 'Rice',
      quantity: 2,
      price: 3.5,
      totalValue: 7,
    ),
    InvoiceDetailsItem(
      productArName: 'زيت',
      productEnName: 'Oil',
      quantity: 1,
      price: 2.25,
      discount: 0.25,
      totalValue: 2,
    ),
  ],
  payWays: const [
    InvoiceDetailsPayWay(
      localValue: 10,
      payWayName: 'نقدي',
      payWayEnName: 'Cash',
    ),
  ],
);

ReceiptElement _e(
  String id,
  ReceiptElementType t, {
  bool visible = true,
  ReceiptAlign align = ReceiptAlign.center,
  String text = '',
}) => ReceiptElement(
  id: id,
  type: t,
  visible: visible,
  align: align,
  customText: text,
);

/// Non-default: reordered, hidden, 2/3/4-column rows, compact, 58 mm.
ReceiptTemplate customLayout() => ReceiptTemplate(
  name: 'Custom',
  paperWidth: ReceiptPaperWidth.mm58,
  elementSpacing: ReceiptSpacing.compact,
  rows: [
    ReceiptRow.single('r_total', _e('total', ReceiptElementType.total)),
    ReceiptRow(
      id: 'r_two',
      columns: [
        ReceiptColumn(
          flex: 7,
          elements: [
            _e(
              'num',
              ReceiptElementType.invoiceNumber,
              align: ReceiptAlign.left,
            ),
          ],
        ),
        ReceiptColumn(
          flex: 3,
          elements: [
            _e(
              'date',
              ReceiptElementType.invoiceDateTime,
              align: ReceiptAlign.right,
            ),
          ],
        ),
      ],
    ),
    ReceiptRow(
      id: 'r_three',
      columns: [
        ReceiptColumn(elements: [_e('cust', ReceiptElementType.customer)]),
        ReceiptColumn(elements: [_e('cash', ReceiptElementType.cashier)]),
        ReceiptColumn(
          elements: [_e('br', ReceiptElementType.branch, visible: false)],
        ),
      ],
    ),
    ReceiptRow(
      id: 'r_four',
      columns: [
        for (final c in ['A', 'B', 'C', 'D'])
          ReceiptColumn(
            elements: [_e('c$c', ReceiptElementType.customText, text: c)],
          ),
      ],
    ),
    ReceiptRow.single('r_table', _e('table', ReceiptElementType.productsTable)),
    ReceiptRow.single(
      'r_name',
      _e('name', ReceiptElementType.companyName, visible: false),
    ),
  ],
);

/// Row → column → element-id skeleton of a document.
List<List<List<String>>> skeleton(ReceiptDocument d) => [
  for (final r in d.rows)
    [
      for (final c in r.columns) [for (final i in c.items) i.id],
    ],
];

const company = CompanyReceiptConfig(name: 'ACME', phone: '123');

({
  ReceiptTemplateStore store,
  ReceiptDesignerCubit cubit,
  ReceiptPrintPipeline pipeline,
})
setupStore() {
  final store = ReceiptTemplateStore(
    kv: InMemoryKeyValueStore(),
    companyKey: () => 'acme',
  );
  store.saveCompany(company);
  final cubit = ReceiptDesignerCubit(store)..load();
  return (store: store, cubit: cubit, pipeline: ReceiptPrintPipeline(store));
}

/// Loads [t] into the designer cubit as the edited layout, then presses Save
/// (the real ReceiptDesignerCubit.save → ReceiptTemplateStore.save path).
Future<void> designAndSave(
  ({
    ReceiptTemplateStore store,
    ReceiptDesignerCubit cubit,
    ReceiptPrintPipeline pipeline,
  })
  s,
  ReceiptTemplate t,
) async {
  await s.store.saveDraft(t);
  s.cubit.load();
  expect(s.cubit.state.dirty, isTrue);
  await s.cubit.save();
}

// Renders a document exactly like the print sheet's off-screen boundary.
Widget printable(ReceiptPrintJob job, GlobalKey key, {bool isAr = false}) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: key,
              child: TemplateReceiptView(
                template: job.template,
                data: job.data,
                document: job.document,
                isAr: isAr,
                widthDots: job.paper.dots,
              ),
            ),
          ),
        ),
      ),
    );

Future<img.Image> capture(WidgetTester tester, GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final png = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bd = await image.toByteData(format: ui.ImageByteFormat.png);
    return bd!.buffer.asUint8List();
  });
  return img.decodePng(png!)!;
}

/// Width in dots of the first ESC/POS raster block (GS v 0 m xL xH yL yH).
({int widthDots, int heightDots}) rasterHeader(List<int> bytes) {
  for (var i = 0; i + 7 < bytes.length; i++) {
    if (bytes[i] == 0x1D && bytes[i + 1] == 0x76 && bytes[i + 2] == 0x30) {
      final wBytes = bytes[i + 4] | (bytes[i + 5] << 8);
      final h = bytes[i + 6] | (bytes[i + 7] << 8);
      return (widthDots: wBytes * 8, heightDots: h);
    }
  }
  throw StateError('no raster block');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final logs = <String>[];
  setUp(() {
    logs.clear();
    ReceiptLayoutLog.listener = (l, m) => logs.add('$l: $m');
  });
  tearDown(() => ReceiptLayoutLog.listener = null);

  // ───────────────── 2. Print uses the saved layout (KEY regression) ─────
  group('Print pipeline uses the SAVED layout', () {
    test(
      'document matches the saved layout and differs from default',
      () async {
        final s = setupStore();
        await designAndSave(s, customLayout());

        final job = s.pipeline.prepare(invoice(), isAr: false);
        final doc = job.document;

        expect(job.layoutError, isNull);
        expect(job.paper, ReceiptPaperWidth.mm58); // saved 58 mm honoured
        expect(doc.widthDots, 384);
        expect(doc.paperWidth, ReceiptPaperWidth.mm58);
        expect(doc.elementSpacing, ReceiptSpacing.compact);
        // Order, rows, columns, visibility (br + company name hidden).
        expect(skeleton(doc), [
          [
            ['total'],
          ],
          [
            ['num'],
            ['date'],
          ],
          [
            ['cust'],
            ['cash'],
            [],
          ],
          [
            ['cA'],
            ['cB'],
            ['cC'],
            ['cD'],
          ],
          [
            ['table'],
          ],
        ]);
        expect(doc.rows[1].columns.map((c) => c.flex), [7, 3]);
        expect(
          doc.rows[1].columns[0].items.single.element.align,
          ReceiptAlign.left,
        );
        expect(
          doc.rows[1].columns[1].items.single.element.align,
          ReceiptAlign.right,
        );

        final defaultDoc = ReceiptDocument.build(
          ReceiptTemplate.defaultTemplate(),
          job.data,
          isAr: false,
        );
        expect(skeleton(doc), isNot(skeleton(defaultDoc)));
        expect(doc.style, isNot(defaultDoc.style));
        await s.cubit.close();
      },
    );

    test('debug trace proves save and print fingerprints match', () async {
      final s = setupStore();
      await designAndSave(s, customLayout());
      s.pipeline.prepare(invoice(), isAr: false);
      final save = logs.firstWhere((l) => l.startsWith('trace: save '));
      final print = logs.firstWhere((l) => l.startsWith('trace: print '));
      expect(
        print.substring('trace: print '.length),
        save.substring('trace: save '.length),
      );
      await s.cubit.close();
    });

    testWidgets(
      'ESC/POS (built-in + Bluetooth) and PDF outputs are rendered from the saved layout',
      (tester) async {
        final s = setupStore();
        await designAndSave(s, customLayout());
        final job = s.pipeline.prepare(invoice(), isAr: false);
        final defaultJob = ReceiptPrintPipeline.build(
          invoice(),
          template: ReceiptTemplate.defaultTemplate(),
          company: company,
          isAr: false,
        );

        final key = GlobalKey();
        await tester.pumpWidget(printable(job, key));
        final image = await capture(tester, key);
        await tester.pumpWidget(printable(defaultJob, key));
        final defaultImage = await capture(tester, key);

        // Both thermal transports send ReceiptBuilder bytes.
        final bytes = (await tester.runAsync(
          () => ReceiptBuilder.build(image, job.paper),
        ))!;
        final defaultBytes = (await tester.runAsync(
          () => ReceiptBuilder.build(defaultImage, defaultJob.paper),
        ))!;
        final h = rasterHeader(bytes);
        expect(h.widthDots, 384); // 58 mm layout → 384-dot raster
        expect(h.heightDots, image.height);
        expect(rasterHeader(defaultBytes).widthDots, 576);
        expect(bytes, isNot(defaultBytes));

        // PDF: a 58 mm roll page (48 mm printable raster), never A4.
        final pdf = (await tester.runAsync(
          () => ReceiptPdfBuilder.build(
            pngBytes: img.encodePng(image),
            widthPx: image.width,
            heightPx: image.height,
            paper: job.paper,
          ),
        ))!;
        expect(pdf.bytes, isNotEmpty);
        expect(image.width / 8.0, 48.0);
        expect(pdf.format.width, closeTo(58 * PdfPageFormat.mm, 0.01));
        expect(pdf.format.height,
            closeTo(image.height / 8.0 * PdfPageFormat.mm, 0.01));
        expect(pdf.format.marginLeft, 0);
        await s.cubit.close();
      },
    );

    test('the paper is always the designer\'s saved paper (no override)',
        () async {
      final s = setupStore();
      for (final paper in ReceiptPaperWidth.values) {
        s.cubit.setPaperWidth(paper);
        await s.cubit.save();
        final job = s.pipeline.prepare(invoice(), isAr: false);
        expect(job.paper, paper);
        expect(job.document.widthDots, paper.dots);
        expect(job.document.paperWidth, paper);
      }
      await s.cubit.close();
    });
  });

  // ───────────────── 3. Cache invalidation ─────────────────
  test(
    'print → change + Save → print again reflects the change (no restart)',
    () async {
      final s = setupStore();
      await designAndSave(s, customLayout());
      final first = s.pipeline.prepare(invoice(), isAr: false).document;

      s.cubit.toggleVisibility('total');
      s.cubit.setElementSpacing(ReceiptSpacing.relaxed);
      s.cubit.setPaperWidth(ReceiptPaperWidth.mm80);
      await s.cubit.save();

      final second = s.pipeline.prepare(invoice(), isAr: false).document;
      expect(skeleton(first).first, [
        ['total'],
      ]);
      expect(second.items.any((i) => i.id == 'total'), isFalse);
      expect(second.elementSpacing, ReceiptSpacing.relaxed);
      expect(second.widthDots, 576);
      await s.cubit.close();
    },
  );

  // ───────────────── 4. Error handling ─────────────────
  test(
    'corrupt saved layout → job carries the error and it is logged',
    () async {
      final kv = InMemoryKeyValueStore();
      await kv.write('rt_acme_active', 'not json at all');
      final pipeline = ReceiptPrintPipeline(
        ReceiptTemplateStore(kv: kv, companyKey: () => 'acme'),
      );
      final job = pipeline.prepare(invoice(), isAr: false);
      expect(job.layoutError, isNotNull);
      expect(logs.where((l) => l.startsWith('error')), isNotEmpty);
    },
  );

  // ───────────────── 5. Preview vs print parity ─────────────────
  group('Preview and print build the identical logical document', () {
    final layouts = <String, ReceiptTemplate>{
      'default (modern)': ReceiptTemplate.defaultTemplate(),
      'custom classic 58mm multi-column': customLayout(),
      'custom modern relaxed 80mm': customLayout().copyWith(
        style: ReceiptStyle.modern,
        paperWidth: ReceiptPaperWidth.mm80,
        elementSpacing: ReceiptSpacing.relaxed,
      ),
    };
    for (final entry in layouts.entries) {
      for (final isAr in [false, true]) {
        test('${entry.key} · ${isAr ? 'ar' : 'en'}', () async {
          final s = setupStore();
          await designAndSave(s, entry.value);
          final job = s.pipeline.prepare(invoice(), isAr: isAr);
          final draft = s.cubit.state.draft;

          // Exactly what the designer preview builds for the same data.
          final preview = TemplateReceiptView(
            template: draft,
            data: job.data,
            isAr: isAr,
            widthDots: draft.paperWidth.dots,
          ).resolvedDocument;
          expect(preview.toJson(), job.document.toJson());

          // And with the preview's own sample data the structure matches.
          final sample = ReceiptDocument.build(
            draft,
            ReceiptRenderData.sample(
              company,
              isAr: isAr,
              // Same labels / thank-you line the designer passes.
              labels: job.data.labels,
              designLabels: job.data.designLabels,
              thankYou: job.data.thankYou,
            ),
            widthDots: draft.paperWidth.dots,
            isAr: isAr,
          );
          expect(skeleton(sample), skeleton(job.document));
          expect(sample.elementSpacing, job.document.elementSpacing);
          expect(sample.widthDots, job.document.widthDots);
          await s.cubit.close();
        });
      }
    }
  });

  // ───────────────── 6. Spacing ─────────────────
  group('Element spacing', () {
    Future<double> height(
      WidgetTester tester,
      ReceiptTemplate t,
      ReceiptRenderData d,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Align(
                alignment: Alignment.topLeft,
                child: TemplateReceiptView(template: t, data: d, isAr: false),
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(TemplateReceiptView)).height;
    }

    ReceiptRenderData probeData({String currency = 'KWD'}) {
      final s = ReceiptRenderData.sample(
        company,
        isAr: false,
        labels: const ReceiptLabels(
          subtotal: 'Subtotal',
          total: 'Total',
          paid: 'Paid',
          remaining: 'Remaining',
          discount: 'Discount',
          customer: 'Customer',
          invoiceNumber: 'No',
          invoiceDateTime: 'Date',
          paymentMethod: 'Pay',
          orderStatus: 'Status',
          customerPhone: 'Phone',
          deliveryAddress: 'Addr',
        ),
      );
      return ReceiptRenderData(
        company: s.company,
        labels: s.labels,
        isSample: true,
        invoiceTitle: s.invoiceTitle,
        invoiceNumber: s.invoiceNumber,
        invoiceNo: s.invoiceNo,
        dateTime: s.dateTime,
        date: s.date,
        invoiceType: s.invoiceType,
        branch: s.branch,
        cashier: s.cashier,
        customer: s.customer,
        customerPhone: s.customerPhone,
        deliveryAddress: s.deliveryAddress,
        orderStatus: s.orderStatus,
        paymentMethod: s.paymentMethod,
        items: s.items,
        subtotal: s.subtotal,
        discount: s.discount,
        addition: s.addition,
        total: s.total,
        paid: s.paid,
        remaining: s.remaining,
        currency: currency,
      );
    }

    // Heights measured on the code BEFORE this change (same probe setup).
    const baseline = {
      'classic mm80': 614.0,
      'modern mm58': 1475.0,
      'modern mm80': 1187.0,
    };

    for (final style in ReceiptStyle.values) {
      for (final w in ReceiptPaperWidth.values) {
        testWidgets('${style.name} ${w.name}: Compact < Normal < Relaxed', (
          tester,
        ) async {
          final base = ReceiptTemplate.defaultTemplate(
            width: w,
          ).copyWith(style: style);
          final d = probeData();
          final compact = await height(
            tester,
            base.copyWith(elementSpacing: ReceiptSpacing.compact),
            d,
          );
          final normal = await height(tester, base, d);
          final relaxed = await height(
            tester,
            base.copyWith(elementSpacing: ReceiptSpacing.relaxed),
            d,
          );
          final zero = await height(
            tester,
            base.copyWith(elementSpacing: 0),
            d,
          );
          expect(zero, lessThan(compact));
          expect(compact, lessThan(normal));
          expect(normal, lessThan(relaxed));
          final b = baseline['${style.name} ${w.name}'];
          if (b != null) {
            expect(normal, b, reason: 'default must equal the old look');
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    // Old renderer vs new renderer, Normal spacing, no currency: measured
    // identical on all four (the old code was run with the same probe).
    const oldLookNoCurrency = {
      'classic mm58': 702.0,
      'classic mm80': 614.0,
      'modern mm58': 1410.0,
      'modern mm80': 1187.0,
    };
    for (final entry in oldLookNoCurrency.entries) {
      testWidgets(
        '${entry.key}: Normal spacing is pixel-identical to the old look',
        (tester) async {
          final parts = entry.key.split(' ');
          final t = ReceiptTemplate.defaultTemplate(
            width: ReceiptPaperWidth.values.byName(parts[1]),
          ).copyWith(style: ReceiptStyle.values.byName(parts[0]));
          expect(t.elementSpacing, ReceiptSpacing.normal);
          expect(await height(tester, t, probeData(currency: '')), entry.value);
        },
      );
    }

    testWidgets('Compact trims the blank band above the first element', (
      tester,
    ) async {
      Future<double> firstTextTop(int spacing) async {
        final t = customLayout().copyWith(elementSpacing: spacing);
        await height(tester, t, probeData());
        final receiptTop = tester
            .getTopLeft(find.byType(TemplateReceiptView))
            .dy;
        final firstText = find
            .descendant(
              of: find.byType(TemplateReceiptView),
              matching: find.byType(Text),
            )
            .first;
        return tester.getTopLeft(firstText).dy - receiptTop;
      }

      final compact = await firstTextTop(ReceiptSpacing.compact);
      final normal = await firstTextTop(ReceiptSpacing.normal);
      expect(compact, lessThan(normal));
      expect(compact, lessThanOrEqualTo(6)); // no blank lines left on top
    });
  });

  // ───────────────── 7. Currency after the amount ─────────────────
  group('Currency after the amount (preview + print)', () {
    final moneyRe = RegExp(r'^-?\d+\.\d{2} (د\.ك|KWD)$');

    test(
      'every money value in the printed document is "amount currency"',
      () async {
        for (final cur in ['د.ك', 'KWD']) {
          for (final isAr in [true, false]) {
            for (final paper in ReceiptPaperWidth.values) {
              final job = ReceiptPrintPipeline.build(
                invoice(currency: cur),
                template: ReceiptTemplate.defaultTemplate(width: paper),
                company: company,
                isAr: isAr,
              );
              final money = job.document.items.where((i) => i.money).toList();
              expect(money, isNotEmpty);
              for (final m in money) {
                expect(m.value, matches(moneyRe));
                expect(m.value.endsWith(cur), isTrue);
                expect(m.ltrValue, isTrue);
              }
              // Grand total always carries the currency.
              final total = money.firstWhere(
                (i) => i.type == ReceiptElementType.total,
              );
              expect(total.value, '9.00 $cur');
            }
          }
        }
      },
    );

    test(
      'products table: inline currency on 80mm, header currency on 58mm',
      () {
        ReceiptDocProducts table(ReceiptPaperWidth paper) =>
            ReceiptPrintPipeline.build(
                  invoice(),
                  template: customLayout().copyWith(paperWidth: paper),
                  company: company,
                  isAr: false,
                ).document.items
                .firstWhere((i) => i.kind == ReceiptDocKind.products)
                .products!;

        final wide = table(ReceiptPaperWidth.mm80);
        expect(wide.currencyInline, isTrue);
        expect(wide.lines.map((l) => l.total), ['7.00 KWD', '2.00 KWD']);
        expect(wide.lines.first.price, '3.50');

        final narrow = table(ReceiptPaperWidth.mm58);
        expect(narrow.currencyInline, isFalse);
        expect(narrow.lines.map((l) => l.total), ['7.00', '2.00']);
        expect(narrow.colTotal, endsWith('(KWD)'));
        expect(narrow.colPrice, endsWith('(KWD)'));
      },
    );

    for (final style in ReceiptStyle.values) {
      testWidgets(
        'rendered money (${style.name}, Arabic RTL) is LTR "amount currency"',
        (tester) async {
          final job = ReceiptPrintPipeline.build(
            invoice(currency: 'د.ك'),
            template: ReceiptTemplate.defaultTemplate().copyWith(style: style),
            company: company,
            isAr: true,
          );
          await tester.pumpWidget(printable(job, GlobalKey(), isAr: true));
          final moneyTexts = tester
              .widgetList<Text>(find.byType(Text))
              .where((t) => (t.data ?? '').contains('د.ك'))
              .toList();
          expect(moneyTexts, isNotEmpty);
          for (final t in moneyTexts) {
            expect(t.data, matches(moneyRe), reason: t.data);
            expect(t.textDirection, TextDirection.ltr, reason: t.data);
          }
        },
      );
    }

    testWidgets(
      'designer preview money (sample data, ar/en/fr) shows amount then currency',
      (tester) async {
        for (final isAr in [true, false]) {
          final data = ReceiptRenderData.sample(
            company,
            isAr: isAr,
            labels: const ReceiptLabels(
              total: 'T',
              subtotal: 'S',
              paid: 'P',
              remaining: 'R',
              discount: 'D',
            ),
          );
          for (final style in ReceiptStyle.values) {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: TemplateReceiptView(
                      template: ReceiptTemplate.defaultTemplate().copyWith(
                        style: style,
                      ),
                      data: data,
                      isAr: isAr,
                    ),
                  ),
                ),
              ),
            );
            final cur = data.currency;
            final texts = tester
                .widgetList<Text>(find.byType(Text))
                .where((t) => (t.data ?? '').contains(cur));
            expect(texts, isNotEmpty);
            for (final t in texts) {
              expect(t.data, matches(moneyRe));
              expect(t.textDirection, TextDirection.ltr);
            }
          }
        }
      },
    );
  });

  // ───────────────── 8. TheOne protection ─────────────────
  group('"Powered by TheOne" is printed last, always', () {
    final attempts = <String, ReceiptTemplate>{
      'every element hidden': customLayout().copyWith(
        rows: [
          for (final r in customLayout().rows)
            ReceiptRow(
              id: r.id,
              columns: [
                for (final c in r.columns)
                  ReceiptColumn(
                    flex: c.flex,
                    elements: [
                      for (final e in c.elements) e.copyWith(visible: false),
                    ],
                  ),
              ],
            ),
        ],
      ),
      'fake branding text placed at the very end': customLayout().copyWith(
        rows: [
          ...customLayout().rows,
          ReceiptRow.single(
            'fake',
            _e('fake', ReceiptElementType.customText, text: 'My shop'),
          ),
        ],
      ),
      'default': ReceiptTemplate.defaultTemplate(),
    };
    for (final entry in attempts.entries) {
      testWidgets(entry.key, (tester) async {
        final s = setupStore();
        await designAndSave(s, entry.value);
        final job = s.pipeline.prepare(invoice(), isAr: false);
        expect(job.document.footer, ReceiptBranding.lines);
        expect(job.document.toJson().keys.last, 'footer');

        await tester.pumpWidget(printable(job, GlobalKey()));
        final texts = find.descendant(
          of: find.byType(TemplateReceiptView),
          matching: find.byType(Text),
        );
        final ordered = texts.evaluate().toList()
          ..sort(
            (a, b) => tester
                .getTopLeft(find.byWidget(a.widget))
                .dy
                .compareTo(tester.getTopLeft(find.byWidget(b.widget)).dy),
          );
        final lastTwo = ordered.reversed
            .take(2)
            .map((e) => (e.widget as Text).data)
            .toList();
        expect(lastTwo, [ReceiptBranding.product, ReceiptBranding.poweredBy]);
        await s.cubit.close();
      });
    }
  });
}
