import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/template_receipt_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Cairo')
      ..addFont(
        rootBundle.load('assets/fonts/Cairo-VariableFont_slnt,wght.ttf'),
      );
    await loader.load();
  });

  double xOf(RenderParagraph p, int index) => p
      .getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      )
      .first
      .left;

  List<({String text, double digitX, double curX})> money(
    WidgetTester tester,
    String cur,
  ) {
    final out = <({String text, double digitX, double curX})>[];
    for (final p in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      final text = p.text.toPlainText();
      final c = text.indexOf(cur);
      final d = text.indexOf(RegExp(r'\d'));
      if (c < 0 || d < 0) continue;
      out.add((text: text, digitX: xOf(p, d), curX: xOf(p, c)));
    }
    return out;
  }

  for (final style in ReceiptStyle.values) {
    for (final isAr in [true, false]) {
      for (final paper in ReceiptPaperWidth.values) {
        testWidgets(
          '${style.name} · ${isAr ? 'ar RTL' : 'en LTR'} · ${paper.name}: amount drawn before currency',
          (tester) async {
            final data = ReceiptRenderData.sample(
              const CompanyReceiptConfig(name: 'ACME'),
              isAr: isAr,
              labels: const ReceiptLabels(
                subtotal: 'S',
                discount: 'D',
                total: 'T',
                paid: 'P',
                remaining: 'R',
              ),
            );
            await tester.pumpWidget(
              MaterialApp(
                theme: ThemeData(fontFamily: 'Cairo'),
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: TemplateReceiptView(
                      template: ReceiptTemplate.defaultTemplate(
                        width: paper,
                      ).copyWith(style: style),
                      data: data,
                      isAr: isAr,
                    ),
                  ),
                ),
              ),
            );
            final found = money(tester, data.currency);
            expect(found.length, greaterThanOrEqualTo(5));
            for (final m in found) {
              expect(
                m.digitX,
                lessThan(m.curX),
                reason: '"${m.text}" must read amount → currency',
              );
            }
          },
        );
      }
    }
  }

  testWidgets('guard: the same string in a plain RTL Text WOULD flip', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Text('9.00 د.ك', style: TextStyle(fontFamily: 'Cairo')),
        ),
      ),
    );
    final m = money(tester, 'د.ك').single;
    expect(m.digitX, greaterThan(m.curX));
  });
}
