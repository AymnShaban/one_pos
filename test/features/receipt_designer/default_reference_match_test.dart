import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/template_receipt_view.dart';

typedef Band = ({int top, int bottom, int left, int right});

List<Band> inkBands(img.Image im, {int paperWidth = 0, int threshold = 235}) {
  final w = paperWidth == 0 ? im.width : paperWidth;
  bool ink(int x, int y) {
    final p = im.getPixel(x, y);
    final a = p.length > 3 ? p.aNormalized : 1.0;
    final lum = (p.r + p.g + p.b) / 3 * a + 255 * (1 - a);
    return lum < threshold;
  }

  final out = <Band>[];
  int? start;
  var l = 1 << 30, r = -1;
  for (var y = 0; y <= im.height; y++) {
    var rowL = 1 << 30, rowR = -1;
    if (y < im.height) {
      for (var x = 0; x < w; x++) {
        if (ink(x, y)) {
          if (x < rowL) rowL = x;
          if (x > rowR) rowR = x;
        }
      }
    }
    if (rowR >= 0) {
      start ??= y;
      if (rowL < l) l = rowL;
      if (rowR > r) r = rowR;
    } else if (start != null) {
      out.add((top: start, bottom: y - 1, left: l, right: r));
      start = null;
      l = 1 << 30;
      r = -1;
    }
  }
  return out;
}

ReceiptRenderData referenceDefaultInvoice({String logoPath = ''}) {
  const items = [
    ('ديتول منظف مطبخ 2 حبة عرض 500 مل', 2.69),
    ('داك - منظف مراحيض ليمون 50 جرام', 1.65),
    ('كلوركس مبيض أصلي 470 مل', 0.29),
    ('فوريسان BLOSSOM سائل معطر جو مركز 125 مل', 1.80),
    ('فوريسان PURS سائل معطر جو مركز 125 مل', 1.80),
    ('هاربيك سائل منظف المراحيض باور بلس الاصلي 750 مل', 1.42),
    ('داستي مزيل الدهون و البقع الصعبة 1 لتر', 2.43),
  ];
  const name = 'شركة ذا ون سيستم The One System';
  return ReceiptRenderData(
    company: CompanyReceiptConfig(
      name: name,
      phone: '66166102 - 222811418',
      logoPath: logoPath,
    ),
    designLabels: const ReceiptLabels(
      invoiceNumber: 'رقم الفاتوره',
      invoiceDateTime: 'تاريخ الطلبيه',
      customer: 'العميل',
      customerPhone: 'الهاتف',
      deliveryAddress: 'عنوان التوصيل',
      subtotal: 'المجموع الفرعي',
      discount: 'الخصم',
      addition: 'الإضافة',
      total: 'السعر النهائى',
      paid: 'المدفوع',
      remaining: 'المتبقي',
      paymentMethod: 'طريقة الدفع',
      orderStatus: 'الحالة',
    ),
    thankYou: 'شكراً لتسوقك من $name',
    invoiceNo: '605',
    date: '20/11/2026',
    customer: 'الصندوق الرئيسي',
    items: [
      for (final (n, p) in items)
        ReceiptLineItem(name: n, quantity: 1, price: p, total: p, unit: 'حبه'),
    ],
    subtotal: 12.08,
    total: 12.08,
    paid: 12.08,
  );
}

Future<void> loadCairo() async {
  final bytes = File(
    'assets/fonts/Cairo-VariableFont_slnt,wght.ttf',
  ).readAsBytesSync();
  final loader = FontLoader('Cairo')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<img.Image> renderReceipt(
  WidgetTester tester,
  ReceiptTemplate template,
  ReceiptRenderData data,
) async {
  await tester.runAsync(loadCairo);
  final key = GlobalKey();
  tester.view.physicalSize = Size(template.paperWidth.dots + 100, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: key,
              child: TemplateReceiptView(template: template, data: data),
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  expect(tester.takeException(), isNull);
  final png = (await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }))!;
  final out = Platform.environment['RECEIPT_RENDER_OUT'];
  if (out != null) {
    Directory(out).createSync(recursive: true);
    File('$out/default_render.png').writeAsBytesSync(png);
  }
  return img.decodePng(png)!;
}

const double referencePxPerDot = 0.951;
const int referenceLeftCrop = 15;
const int referencePaperRight = 533;

List<Band> referenceBandsInDots() {
  final ref = img.decodeJpg(File('design/default.jpeg').readAsBytesSync())!;
  int d(int px) => (px / referencePxPerDot).round();
  return [
    for (final b in inkBands(ref, paperWidth: referencePaperRight))
      if (b.right - b.left < referencePaperRight - 5)
        (
          top: d(b.top),
          bottom: d(b.bottom),
          left: d(b.left + referenceLeftCrop),
          right: d(b.right + referenceLeftCrop),
        ),
  ];
}

String describe(Band b) =>
    'y${b.top}-${b.bottom} h${b.bottom - b.top + 1} x${b.left}-${b.right}';

const int tolerance = 4;

void main() {
  testWidgets('the default template reproduces design/default.jpeg', (
    tester,
  ) async {
    final refBands = referenceBandsInDots();
    final render = await renderReceipt(
      tester,
      ReceiptTemplate.defaultTemplate(),
      referenceDefaultInvoice(),
    );
    expect(render.width, 576, reason: '80 mm paper');
    final got = inkBands(render);
    final report = StringBuffer();
    var misses = 0;
    for (final r in refBands) {
      if (r.bottom - r.top < 5 && r.right - r.left < 50) continue;
      final cy = (r.top + r.bottom) / 2;
      final match = got.where((g) {
        final gy = (g.top + g.bottom) / 2;
        return (gy - cy).abs() <= tolerance &&
            (g.left - r.left).abs() <= tolerance &&
            (g.right - r.right).abs() <= tolerance;
      });
      if (match.isEmpty) misses++;
      report.writeln(
        '${match.isEmpty ? 'MISS' : 'ok  '} ref ${describe(r)}'
        '${match.isEmpty ? '' : '   got ${describe(match.first)}'}',
      );
    }
    expect(misses, 0, reason: report.toString());
    expect(got.last.bottom, closeTo(refBands.last.bottom, tolerance));
  });

  testWidgets('the default logo has the reference position and size', (
    tester,
  ) async {
    final logo = referenceBandsInDots().first;
    final render = await renderReceipt(
      tester,
      ReceiptTemplate.defaultTemplate(),
      referenceDefaultInvoice(),
    );
    final got = inkBands(render).first;
    expect(got.top, closeTo(logo.top, tolerance));
    expect(got.bottom, closeTo(logo.bottom, tolerance));
    expect(got.left, closeTo(logo.left, tolerance));
    expect(got.right, closeTo(logo.right, tolerance));
  });

  testWidgets('a custom logo replaces the default one in the same place', (
    tester,
  ) async {
    final dir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('custom_logo'),
    );
    addTearDown(() => dir!.delete(recursive: true));
    final file = File('${dir!.path}/logo.png');
    final black = img.Image(width: 140, height: 60)
      ..clear(img.ColorRgb8(0, 0, 0));
    file.writeAsBytesSync(img.encodePng(black));

    final render = await renderReceipt(
      tester,
      ReceiptTemplate.defaultTemplate(),
      referenceDefaultInvoice(logoPath: file.path),
    );
    final top = inkBands(render).first;
    expect(top.bottom - top.top + 1, closeTo(64, 1));
    expect((top.left + top.right) / 2, closeTo(288, 2), reason: 'centred');
    final p = render.getPixel(288, (top.top + top.bottom) ~/ 2);
    expect(p.r, lessThan(30));
    expect(p.b, lessThan(30));
  });
}
