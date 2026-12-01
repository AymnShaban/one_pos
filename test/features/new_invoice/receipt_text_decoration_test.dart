import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/template_receipt_view.dart';

import 'invoice_print_engine_test.dart' show invoice;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fallbackRed = Color(0xD0FF0000);

  Iterable<TextStyle?> styles(InlineSpan span) sync* {
    yield span.style;
    if (span is TextSpan) {
      for (final child in span.children ?? const <InlineSpan>[]) {
        yield* styles(child);
      }
    }
  }

  Future<List<RichText>> renderInRootOverlay(
    WidgetTester tester,
    ReceiptPrintJob job, {
    required bool isAr,
  }) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) =>
          ReceiptPrintSurface(boundaryKey: key, job: job, isAr: isAr),
    );
    Overlay.of(ctx, rootOverlay: true).insert(entry);
    await tester.pump();
    final texts = tester
        .widgetList<RichText>(
          find.descendant(of: find.byKey(key), matching: find.byType(RichText)),
        )
        .toList();
    entry
      ..remove()
      ..dispose();
    await tester.pump();
    return texts;
  }

  for (final style in ReceiptStyle.values) {
    for (final paper in ReceiptPaperWidth.values) {
      for (final isAr in [true, false]) {
        testWidgets('${style.name} ${paper.name} ${isAr ? 'ar' : 'en'}: '
            'printed text carries no underline / fallback style', (
          tester,
        ) async {
          final job = InvoicePrintEngine.job(
            invoice(),
            template: ReceiptTemplate.defaultTemplate(
              width: paper,
            ).copyWith(style: style),
            company: const CompanyReceiptConfig(name: 'ACME متجر', phone: '1'),
            isAr: isAr,
          );
          final texts = await renderInRootOverlay(tester, job, isAr: isAr);
          expect(texts, isNotEmpty);
          for (final text in texts) {
            for (final s in styles(text.text).whereType<TextStyle>()) {
              final label = '"${text.text.toPlainText()}"';
              expect(
                s.decoration ?? TextDecoration.none,
                TextDecoration.none,
                reason: '$label is underlined',
              );
              expect(
                s.fontFamily,
                isNot('monospace'),
                reason: '$label uses the fallback font',
              );
              expect(
                s.color,
                isNot(fallbackRed),
                reason: '$label uses the fallback colour',
              );
            }
          }
        });
      }
    }
  }

  testWidgets('print and designer preview resolve the same text styles', (
    tester,
  ) async {
    final job = InvoicePrintEngine.job(
      invoice(),
      template: ReceiptTemplate.defaultTemplate().copyWith(
        style: ReceiptStyle.classic,
      ),
      company: const CompanyReceiptConfig(name: 'ACME', phone: '1'),
      isAr: false,
    );
    final printed = await renderInRootOverlay(tester, job, isAr: false);

    final previewKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: KeyedSubtree(
              key: previewKey,
              child: TemplateReceiptView(
                template: job.template,
                data: job.data,
                document: job.document,
                isAr: false,
                widthDots: job.paper.dots,
              ),
            ),
          ),
        ),
      ),
    );
    final preview = tester
        .widgetList<RichText>(
          find.descendant(
            of: find.byKey(previewKey),
            matching: find.byType(RichText),
          ),
        )
        .toList();

    expect(preview.length, printed.length);
    for (var i = 0; i < printed.length; i++) {
      expect(
        printed[i].text.style,
        preview[i].text.style,
        reason: '"${printed[i].text.toPlainText()}"',
      );
    }
  });
}
