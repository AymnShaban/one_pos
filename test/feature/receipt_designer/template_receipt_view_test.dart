import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_branding.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/template_receipt_view.dart';

/// These tests exercise the SHARED renderer that both the live preview and the
/// actual print raster use. Whatever these assert about layout, ordering,
/// visibility and branding therefore holds for the real ESC/POS payload too —
/// `ReceiptBuilder` only rasterizes this exact widget to an image.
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

  // Wraps a flat element list into single-column rows (the classic linear
  // layout) so these renderer tests read the same as before the v2 model.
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
          // name set, address empty → address must be omitted entirely.
          data: const ReceiptRenderData(
            company: CompanyReceiptConfig(name: 'Only Name'),
          ),
        ),
      );
      expect(find.text('Only Name'), findsOneWidget);
      // No empty/placeholder address text slipped in: the only visible texts are
      // the company name and the branding lines.
      final texts = tester.widgetList<Text>(find.byType(Text)).length;
      expect(texts, 3); // name + 2 branding lines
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
      // Key/value line: label at the start, value at the end of one row.
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Jane Doe'), findsOneWidget);
      final label = tester.getRect(find.text('Customer'));
      final value = tester.getRect(find.text('Jane Doe'));
      expect(label.center.dy, closeTo(value.center.dy, 1));
      // isAr defaults to true (RTL): label at the right, value at the left.
      expect(label.left, greaterThan(value.right));
    });
  });

  group('Preview wrapper layout (mirrors PrintSettingsScreen preview)', () {
    // The redesigned screen renders the receipt inside a width-constrained
    // FittedBox so the zoom slider can scale it. Guard that this exact nesting
    // lays out without an unbounded-constraints exception, at both paper widths.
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
