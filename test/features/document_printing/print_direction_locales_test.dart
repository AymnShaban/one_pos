import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/shared/printing/report_print_helpers.dart';

import '../../helpers/pump_app.dart';
import 'report_print_test_kit.dart';
import 'document_print_fakes.dart';

void main() {
  for (final (code, dir) in const [
    ('ar', TextDirection.rtl),
    ('fa', TextDirection.rtl),
    ('ur', TextDirection.rtl),
    ('en', TextDirection.ltr),
    ('fr', TextDirection.ltr),
    ('hi', TextDirection.ltr),
  ]) {
    testWidgets('$code printed documents use ${dir.name}', (tester) async {
      DocumentContext? doc;
      await pumpApp(
        tester,
        Builder(
          builder: (c) {
            doc = ReportPrintHelpers.context(c);
            return const SizedBox();
          },
        ),
        locale: Locale(code),
        registerDependencies: (g) =>
            registerPrinting(g, FakePort(), memoryPrefs()),
      );
      expect(doc!.isRtl, dir == TextDirection.rtl);
      expect(doc!.isAr, code == 'ar');
      await pumpApp(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DocumentPage(context: doc!, children: const [Text('x')]),
        ),
        locale: Locale(code),
        registerDependencies: (g) =>
            registerPrinting(g, FakePort(), memoryPrefs()),
      );
      final inner = tester.widget<Directionality>(
        find
            .descendant(
              of: find.byType(DocumentPage),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(inner.textDirection, dir);
    });
  }
}
