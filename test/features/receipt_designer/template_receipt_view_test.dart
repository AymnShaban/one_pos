import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_branding.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/template_receipt_view.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  ReceiptElement el(
    ReceiptElementType t, {
    bool visible = true,
    String text = '',
  }) => ReceiptElement(
    id: '${t.name}_$text',
    type: t,
    visible: visible,
    customText: text,
  );

  ReceiptTemplate tmpl(List<ReceiptElement> els) =>
      ReceiptTemplate(rows: ReceiptTemplate.migrateElements(els));

  const labels = ReceiptLabels(customer: 'Customer', total: 'Total');

  group('Protected branding (enforced in the render/print layer)', () {
    testWidgets('always printed, even for an empty template', (tester) async {
      await pump(
        tester,
        const TemplateReceiptView(
          template: ReceiptTemplate(rows: []),
          data: ReceiptRenderData(),
        ),
      );
      expect(find.text(ReceiptBranding.poweredBy), findsOneWidget);
      expect(find.text(ReceiptBranding.product), findsOneWidget);
    });

    testWidgets('cannot be hidden by turning every element off', (
      tester,
    ) async {
      final template = tmpl([
        el(ReceiptElementType.companyName, visible: false),
        el(ReceiptElementType.total, visible: false),
      ]);
      await pump(
        tester,
        TemplateReceiptView(
          template: template,
          data: const ReceiptRenderData(
            company: CompanyReceiptConfig(name: 'Shop'),
            total: 5,
          ),
        ),
      );
      expect(find.text(ReceiptBranding.poweredBy), findsOneWidget);
    });
  });

  group('Visibility & empty-field omission', () {
    testWidgets('a hidden custom element is not rendered', (tester) async {
      final template = tmpl([
        el(ReceiptElementType.customText, text: 'VISIBLE'),
        el(ReceiptElementType.customText, text: 'SECRET', visible: false),
      ]);
      await pump(
        tester,
        TemplateReceiptView(
          template: template,
          data: const ReceiptRenderData(),
        ),
      );
      expect(find.text('VISIBLE'), findsOneWidget);
      expect(find.text('SECRET'), findsNothing);
    });

    testWidgets('an empty company field prints nothing', (tester) async {
      final template = tmpl([
        el(ReceiptElementType.companyName),
        el(ReceiptElementType.companyAddress),
      ]);
      await pump(
        tester,
        TemplateReceiptView(
          template: template,
          data: const ReceiptRenderData(
            company: CompanyReceiptConfig(name: 'Only Name'),
          ),
        ),
      );
      expect(find.text('Only Name'), findsOneWidget);
      final texts = tester.widgetList<Text>(find.byType(Text)).length;
      expect(texts, 3);
    });
  });

  group('Ordering & dynamic data', () {
    testWidgets('elements print in template order', (tester) async {
      final template = tmpl([
        el(ReceiptElementType.customText, text: 'TOP'),
        el(ReceiptElementType.customText, text: 'BOTTOM'),
      ]);
      await pump(
        tester,
        TemplateReceiptView(
          template: template,
          data: const ReceiptRenderData(),
        ),
      );
      final top = tester.getTopLeft(find.text('TOP')).dy;
      final bottom = tester.getTopLeft(find.text('BOTTOM')).dy;
      expect(top, lessThan(bottom));
    });

    testWidgets('real invoice data renders with its label', (tester) async {
      final template = tmpl([el(ReceiptElementType.customer)]);
      await pump(
        tester,
        TemplateReceiptView(
          template: template,
          data: const ReceiptRenderData(labels: labels, customer: 'Jane Doe'),
        ),
      );
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Jane Doe'), findsOneWidget);
      final label = tester.getRect(find.text('Customer'));
      final value = tester.getRect(find.text('Jane Doe'));
      expect(label.center.dy, closeTo(value.center.dy, 1));
      expect(label.left, greaterThan(value.right));
    });
  });

  group('Preview wrapper layout (mirrors PrintSettingsScreen preview)', () {
    Future<void> pumpPreview(
      WidgetTester tester,
      double displayW,
      ReceiptPaperWidth w,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: displayW,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: TemplateReceiptView(
                        template: ReceiptTemplate.defaultTemplate(width: w),
                        data: ReceiptRenderData.sample(
                          const CompanyReceiptConfig(name: 'Preview Co'),
                          labels: labels,
                        ),
                        widthDots: w.dots,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('lays out at 100% fit for 80mm without exception', (
      tester,
    ) async {
      await pumpPreview(tester, 343, ReceiptPaperWidth.mm80);
      expect(tester.takeException(), isNull);
      expect(find.text(ReceiptBranding.poweredBy), findsOneWidget);
    });

    testWidgets('lays out when zoomed (narrow width) for 58mm', (tester) async {
      await pumpPreview(tester, 170, ReceiptPaperWidth.mm58);
      expect(tester.takeException(), isNull);
      expect(find.text('Preview Co'), findsOneWidget);
    });
  });

  group('Paper width', () {
    testWidgets('58mm renders at 384 dots wide', (tester) async {
      await pump(
        tester,
        const TemplateReceiptView(
          template: ReceiptTemplate(
            paperWidth: ReceiptPaperWidth.mm58,
            rows: [],
          ),
          data: ReceiptRenderData(),
        ),
      );
      expect(tester.getSize(find.byType(TemplateReceiptView)).width, 384);
    });

    testWidgets('80mm renders at 576 dots wide', (tester) async {
      await pump(
        tester,
        const TemplateReceiptView(
          template: ReceiptTemplate(
            paperWidth: ReceiptPaperWidth.mm80,
            rows: [],
          ),
          data: ReceiptRenderData(),
        ),
      );
      expect(tester.getSize(find.byType(TemplateReceiptView)).width, 576);
    });

    testWidgets('widthDots override wins over the template paper width', (
      tester,
    ) async {
      await pump(
        tester,
        const TemplateReceiptView(
          template: ReceiptTemplate(
            paperWidth: ReceiptPaperWidth.mm80,
            rows: [],
          ),
          data: ReceiptRenderData(),
          widthDots: 384,
        ),
      );
      expect(tester.getSize(find.byType(TemplateReceiptView)).width, 384);
    });
  });
}
