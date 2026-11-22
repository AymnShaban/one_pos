import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_branding.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/template_receipt_view.dart';

/// Default Invoice (ReceiptStyle.modern) — the reproduction of
/// `design/defaultInvoice.png` + `design/defaultInvoice.png_1.png`.
///
/// Set `RECEIPT_RENDER_OUT=dir` to also write PNG renders (with the real Cairo
/// font) for side-by-side visual comparison against the reference images.
Map<String, dynamic> _tr(String lang) =>
    json.decode(File('assets/translation/$lang.json').readAsStringSync())
        as Map<String, dynamic>;

ReceiptLabels _designLabels(String lang) {
  final d = (_tr(lang)['receipt_designer'] as Map)['default_invoice'] as Map;
  String k(String key) => d[key] as String;
  return ReceiptLabels(
    invoiceNumber: k('invoice_number'),
    invoiceDateTime: k('order_date'),
    customer: k('customer'),
    customerPhone: k('phone'),
    deliveryAddress: k('delivery_address'),
    subtotal: k('subtotal'),
    discount: k('discount'),
    addition: k('addition'),
    total: k('total'),
    paid: k('paid'),
    remaining: k('remaining'),
    paymentMethod: k('payment_method'),
    orderStatus: k('status'),
  );
}

String _thankYou(String lang, String name) =>
    ((_tr(lang)['receipt_designer'] as Map)['default_invoice']
            as Map)['thank_you_named']
        .toString()
        .replaceAll('{name}', name);

/// Exactly the invoice shown in the reference images.
ReceiptRenderData referenceInvoice({
  String lang = 'ar',
  String logoPath = '',
  List<ReceiptLineItem>? items,
  double discount = 0,
  double addition = 0,
  double paid = 401.30,
  String customerPhone = '01224739338',
  String deliveryAddress = 'المحافظة :الشرقية المنطقة :الزقازيق 1234',
  String orderStatus = 'لم يتم التسليم',
}) {
  final its =
      items ??
      const [
        ReceiptLineItem(
          name: 'ستينج زجاج شعير 275 مل',
          quantity: 2,
          price: 144.15,
          total: 288.30,
          unit: 'بالتة',
        ),
        ReceiptLineItem(
          name: 'بسكويت تيستى بايتس جوزهند - 5جنيه',
          quantity: 2,
          price: 50.00,
          total: 100.00,
          unit: 'علبة',
        ),
        ReceiptLineItem(
          name: 'شامبو سباركل-أكياس(2 جنيه)',
          quantity: 1,
          price: 13.00,
          total: 13.00,
          unit: 'شريط',
        ),
      ];
  final subtotal = its.fold<double>(0, (s, i) => s + i.total);
  final total = subtotal - discount + addition;
  return ReceiptRenderData(
    company: CompanyReceiptConfig(
      name: 'أبو لاشين',
      phone: '201289064242',
      logoPath: logoPath,
    ),
    designLabels: _designLabels(lang),
    thankYou: _thankYou(lang, 'أبو لاشين'),
    invoiceNo: '10316',
    invoiceNumber: 'INV-010316',
    date: '27/10/2026',
    customer: 'GAMAL',
    customerPhone: customerPhone,
    deliveryAddress: deliveryAddress,
    paymentMethod: 'الدفع عند الاستلام',
    orderStatus: orderStatus,
    items: its,
    subtotal: subtotal,
    discount: discount,
    addition: addition,
    total: total,
    paid: paid,
    remaining: total - paid,
    currency: 'ج.م',
  );
}

Future<void> _loadCairo() async {
  final bytes = File(
    'assets/fonts/Cairo-VariableFont_slnt,wght.ttf',
  ).readAsBytesSync();
  final loader = FontLoader('Cairo')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

void main() {
  final template = ReceiptTemplate.defaultTemplate();

  Future<void> pumpReceipt(
    WidgetTester tester,
    ReceiptRenderData data, {
    bool isAr = true,
    ReceiptPaperWidth width = ReceiptPaperWidth.mm80,
    ReceiptTemplate? tmpl,
    Key? boundaryKey,
  }) async {
    // Wide enough for every paper (A4 is laid out 1520 dots wide).
    tester.view.physicalSize = Size(math.max(800, width.dots).toDouble(), 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: boundaryKey,
                child: TemplateReceiptView(
                  template: tmpl ?? template,
                  data: data,
                  isAr: isAr,
                  widthDots: width.dots,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('Default template = the reference design', () {
    test('is the modern style with the reference section order', () {
      expect(template.style, ReceiptStyle.modern);
      expect(template.elements.map((e) => e.type).toList(), [
        ReceiptElementType.companyLogo,
        ReceiptElementType.companyName,
        ReceiptElementType.companyPhone,
        ReceiptElementType.divider,
        ReceiptElementType.invoiceNumber,
        ReceiptElementType.invoiceDateTime,
        ReceiptElementType.customer,
        ReceiptElementType.customerPhone,
        ReceiptElementType.deliveryAddress,
        ReceiptElementType.divider,
        ReceiptElementType.productsTable,
        ReceiptElementType.divider,
        ReceiptElementType.subtotal,
        ReceiptElementType.discount,
        ReceiptElementType.addition,
        ReceiptElementType.total,
        ReceiptElementType.paid,
        ReceiptElementType.remaining,
        ReceiptElementType.divider,
        ReceiptElementType.paymentMethod,
        ReceiptElementType.orderStatus,
        ReceiptElementType.thankYou,
      ]);
      // unique element ids (dividers included) so the designer can edit each
      final ids = template.elements.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('new installs (nothing saved) get the Default Invoice', () {
      expect(ReceiptTemplate.decode(null).style, ReceiptStyle.modern);
    });

    test('round-trips through JSON keeping the modern style', () {
      final back = ReceiptTemplate.decode(template.encode());
      expect(back.style, ReceiptStyle.modern);
      expect(back.elements.length, template.elements.length);
    });

    test('saved custom templates without a style stay classic (unchanged)', () {
      final legacy = jsonEncode({
        'schemaVersion': 2,
        'name': 'Mine',
        'paperWidth': 'mm58',
        'rows': [
          {
            'id': 'r1',
            'columns': [
              {
                'flex': 1,
                'elements': [
                  {
                    'id': 'total',
                    'type': 'total',
                    'fontSize': 20,
                    'bold': true,
                  },
                ],
              },
            ],
          },
        ],
      });
      final t = ReceiptTemplate.decode(legacy);
      expect(t.style, ReceiptStyle.classic);
      expect(t.name, 'Mine');
      expect(t.paperWidth, ReceiptPaperWidth.mm58);
      expect(t.elements.single.fontSize, 20);
    });

    test('designer edits keep the style (copyWith)', () {
      final edited = template.copyWith(paperWidth: ReceiptPaperWidth.mm58);
      expect(edited.style, ReceiptStyle.modern);
      expect(ReceiptBranding.enforce(edited).style, ReceiptStyle.modern);
    });
  });

  group('Rendering with real invoice data', () {
    testWidgets('Arabic: every reference element is rendered', (tester) async {
      await pumpReceipt(tester, referenceInvoice());
      for (final s in [
        'أبو لاشين',
        '201289064242',
        'رقم الفاتوره',
        '10316',
        'تاريخ الطلبيه',
        '27/10/2026',
        'العميل',
        'GAMAL',
        'الهاتف',
        '01224739338',
        'عنوان التوصيل',
        'المحافظة :الشرقية المنطقة :الزقازيق 1234',
        'ستينج زجاج شعير 275 مل',
        '2 × 144.15  •  بالتة',
        '288.30 ج.م',
        'بسكويت تيستى بايتس جوزهند - 5جنيه',
        '2 × 50.00  •  علبة',
        '100.00 ج.م',
        'شامبو سباركل-أكياس(2 جنيه)',
        '1 × 13.00  •  شريط',
        '13.00 ج.م',
        'المجموع الفرعي',
        'السعر النهائى',
        'المدفوع',
        'طريقة الدفع',
        'الدفع عند الاستلام',
        'الحالة',
        'لم يتم التسليم',
        'شكراً لتسوقك من أبو لاشين',
      ]) {
        expect(find.text(s), findsWidgets, reason: 'missing "$s"');
      }
      // subtotal, final total and paid all show 401.30
      expect(find.text('401.30 ج.م'), findsNWidgets(3));
      // zero discount / addition / remaining are not shown (as in reference)
      expect(find.text('الخصم'), findsNothing);
      expect(find.text('المتبقي'), findsNothing);
      // the old classic table header is gone
      expect(find.text('الصنف'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Arabic: labels at the right, values in the value column', (
      tester,
    ) async {
      await pumpReceipt(tester, referenceInvoice());
      final receipt = tester.getRect(find.byType(TemplateReceiptView));
      final label = tester.getRect(find.text('رقم الفاتوره'));
      final value = tester.getRect(find.text('10316'));
      expect(label.center.dx, greaterThan(value.center.dx)); // RTL
      // value column starts ~42% in from the start (right) side
      final valueStartFromRight =
          (receipt.right - receipt.width * 0.076) -
          value.right; // distance from content start
      final contentW = receipt.width * (1 - 2 * 0.076);
      expect(valueStartFromRight / contentW, closeTo(0.42, 0.03));
      // values share one column edge
      final v2 = tester.getRect(find.text('GAMAL'));
      expect(v2.right, closeTo(value.right, 0.5));
      // item line total sits at the end (left) side
      final itemTotal = tester.getRect(find.text('288.30 ج.م'));
      expect(itemTotal.left, closeTo(receipt.left + receipt.width * 0.076, 1));
    });

    testWidgets('English: mirrored LTR layout', (tester) async {
      await pumpReceipt(tester, referenceInvoice(lang: 'en'), isAr: false);
      final label = tester.getRect(find.text('Invoice No.'));
      final value = tester.getRect(find.text('10316'));
      expect(label.center.dx, lessThan(value.center.dx));
      expect(find.text('Final Price'), findsOneWidget);
      expect(find.text('Order Date'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final w in ReceiptPaperWidth.values) {
      testWidgets('${w.label}: fits the paper width with no overflow', (
        tester,
      ) async {
        await pumpReceipt(tester, referenceInvoice(), width: w);
        expect(
          tester.getSize(find.byType(TemplateReceiptView)).width,
          w.dots.toDouble(),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('long product names wrap without overflow (58mm)', (
      tester,
    ) async {
      final long = 'منتج باسم طويل جداً ' * 8;
      await pumpReceipt(
        tester,
        referenceInvoice(
          items: [
            ReceiptLineItem(
              name: long,
              quantity: 1234.5,
              price: 98765.43,
              total: 121926922.38,
              unit: 'كرتونة كبيرة جداً',
            ),
          ],
        ),
        width: ReceiptPaperWidth.mm58,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(long), findsOneWidget);
    });

    testWidgets('many products all appear in order', (tester) async {
      final items = [
        for (var i = 1; i <= 25; i++)
          ReceiptLineItem(
            name: 'Item $i',
            quantity: i,
            price: 1.5,
            total: i * 1.5,
          ),
      ];
      await pumpReceipt(tester, referenceInvoice(items: items));
      for (var i = 1; i <= 25; i++) {
        expect(find.text('Item $i'), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text('Item 1')).dy,
        lessThan(tester.getTopLeft(find.text('Item 25')).dy),
      );
      // unit missing → detail has no dangling bullet
      expect(find.text('3 × 1.50'), findsOneWidget);
    });

    testWidgets('discount, addition and remaining appear when non-zero', (
      tester,
    ) async {
      await pumpReceipt(
        tester,
        referenceInvoice(discount: 20, addition: 5, paid: 300),
      );
      expect(find.text('الخصم'), findsOneWidget);
      expect(find.text('20.00 ج.م'), findsOneWidget);
      expect(find.text('الإضافة'), findsOneWidget);
      expect(find.text('5.00 ج.م'), findsOneWidget);
      expect(find.text('386.30 ج.م'), findsOneWidget); // 401.30 - 20 + 5
      expect(find.text('المتبقي'), findsOneWidget);
      expect(find.text('86.30 ج.م'), findsOneWidget);
    });

    testWidgets('missing optional info hides the row (no empty labels)', (
      tester,
    ) async {
      await pumpReceipt(
        tester,
        referenceInvoice(
          customerPhone: '',
          deliveryAddress: '',
          orderStatus: '',
        ).copyForTest(company: const CompanyReceiptConfig()),
      );
      expect(find.text('الهاتف'), findsNothing);
      expect(find.text('عنوان التوصيل'), findsNothing);
      expect(find.text('الحالة'), findsNothing);
      expect(find.text('201289064242'), findsNothing);
      expect(find.text('العميل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mandatory TheOne branding is still printed', (tester) async {
      await pumpReceipt(tester, referenceInvoice());
      expect(find.text(ReceiptBranding.poweredBy), findsOneWidget);
      expect(find.text(ReceiptBranding.product), findsOneWidget);
    });

    testWidgets('classic templates still render the classic layout', (
      tester,
    ) async {
      final classic = ReceiptTemplate(
        rows: ReceiptTemplate.migrateElements(const [
          ReceiptElement(id: 'c', type: ReceiptElementType.customer),
          ReceiptElement(id: 'p', type: ReceiptElementType.productsTable),
        ]),
      );
      await pumpReceipt(
        tester,
        const ReceiptRenderData(
          labels: ReceiptLabels(customer: 'Customer', colItem: 'Item'),
          customer: 'Jane',
          items: [ReceiptLineItem(name: 'X', quantity: 1, price: 1, total: 1)],
        ),
        tmpl: classic,
        isAr: false,
      );
      expect(find.text('Customer'), findsOneWidget); // label/value row
      expect(find.text('Jane'), findsOneWidget);
      expect(find.text('Item'), findsOneWidget); // table header
    });
  });

  group('Visual render (real Cairo font)', () {
    final outDir = Platform.environment['RECEIPT_RENDER_OUT'];

    for (final c in [
      ('ar_80mm', 'ar', ReceiptPaperWidth.mm80),
      ('ar_58mm', 'ar', ReceiptPaperWidth.mm58),
      ('en_80mm', 'en', ReceiptPaperWidth.mm80),
    ]) {
      testWidgets('renders ${c.$1} to a raster', (tester) async {
        await tester.runAsync(_loadCairo);
        final key = GlobalKey();
        await pumpReceipt(
          tester,
          referenceInvoice(lang: c.$2),
          isAr: c.$2 == 'ar',
          width: c.$3,
          boundaryKey: key,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        if (outDir == null) return;
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory(outDir).createSync(recursive: true);
          File(
            '$outDir/default_invoice_${c.$1}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      });
    }
  });
}

extension on ReceiptRenderData {
  ReceiptRenderData copyForTest({CompanyReceiptConfig? company}) =>
      ReceiptRenderData(
        company: company ?? this.company,
        designLabels: designLabels,
        thankYou: thankYou,
        invoiceNo: invoiceNo,
        date: date,
        customer: customer,
        customerPhone: customerPhone,
        deliveryAddress: deliveryAddress,
        orderStatus: orderStatus,
        paymentMethod: paymentMethod,
        items: items,
        subtotal: subtotal,
        total: total,
        paid: paid,
        remaining: remaining,
        currency: currency,
      );
}
