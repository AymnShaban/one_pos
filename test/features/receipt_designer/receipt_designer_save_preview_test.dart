import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/columns_selector.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/designer_header.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/receipt_paper.dart';
import 'receipt_designer_redesign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Save status', () {
    testWidgets('disabled when clean → unsaved → saved', (tester) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);

      ButtonStyleButton save() => tester.widget<ButtonStyleButton>(
        find.byKey(const ValueKey('designer_save_button')),
      );
      expect(save().onPressed, isNull);
      expect(find.byKey(const ValueKey('save_status_saved')), findsOneWidget);

      await cubit.dispatch(ReceiptDesignerVisibilityToggled('num'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_unsaved')), findsOneWidget);
      expect(save().onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('designer_save_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_saved')), findsOneWidget);
      expect(cubit.state.dirty, isFalse);
    });

    testWidgets('a failing save shows "Save failed", stays retryable', (
      tester,
    ) async {
      final cubit = designerBloc(kv: FailingKv());
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      await cubit.dispatch(ReceiptDesignerVisibilityToggled('companyName'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('designer_save_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_failed')), findsOneWidget);
      expect(cubit.state.dirty, isTrue);
      final btn = tester.widget<ButtonStyleButton>(
        find.byKey(const ValueKey('designer_save_button')),
      );
      expect(btn.onPressed, isNotNull);
    });
  });

  group('Preview tab', () {
    testWidgets('58/80 switch changes the paper width proportionally', (
      tester,
    ) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      await openDesignerPreview(tester);

      final paper = find.byType(ReceiptPaper);
      final w80 = tester.getSize(paper).width;
      await tester.tap(find.byKey(const ValueKey('paper_mm58')));
      await tester.pumpAndSettle();
      expect(cubit.state.draft.paperWidth, ReceiptPaperWidth.mm58);
      final w58 = tester.getSize(paper).width;
      expect(w58, lessThan(w80));
      expect(w58 / w80, closeTo(384 / 576, 0.02));
      expect(tester.takeException(), isNull);
    });

    testWidgets('zoom changes the paper size', (tester) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      await openDesignerPreview(tester);
      final before = tester.getSize(find.byType(ReceiptPaper)).width;
      await tester.tap(find.byKey(const ValueKey('zoom_out')));
      await tester.pumpAndSettle();
      expect(find.text('90%'), findsOneWidget);
      expect(tester.getSize(find.byType(ReceiptPaper)).width, lessThan(before));
    });

    testWidgets('tapping an element in the preview selects it', (tester) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      await openDesignerPreview(tester);
      await tester.tap(find.byKey(const ValueKey('receipt_el_cust')));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedId, 'cust');
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(const ValueKey('receipt_el_cust')),
              matching: find.byType(Container),
            )
            .first,
      );
      final deco = box.foregroundDecoration as BoxDecoration?;
      expect(deco?.border, isNotNull);
    });

    testWidgets('preview updates live from the elements tab', (tester) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      await openDesignerPreview(tester);
      expect(find.byKey(const ValueKey('receipt_el_cust')), findsOneWidget);
      await cubit.dispatch(ReceiptDesignerVisibilityToggled('cust'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('receipt_el_cust')), findsNothing);
    });
  });

  group('Locales and sizes', () {
    for (final loc in const [Locale('ar'), Locale('en'), Locale('fr')]) {
      for (final size in const [Size(320, 640), Size(1024, 1366)]) {
        testWidgets('${loc.languageCode} @ ${size.width.toInt()}w: both tabs '
            'lay out', (tester) async {
          final cubit = designerBloc();
          addTearDown(cubit.close);
          await pumpDesigner(tester, cubit, size: size, locale: loc);
          expect(tester.takeException(), isNull);
          expect(find.byType(DesignerTitleBlock), findsOneWidget);
          final dir = Directionality.of(
            tester.element(find.byType(DesignerTitleBlock)),
          );
          expect(
            dir,
            loc.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          await tester.tap(
            find.byKey(const ValueKey('element_line_companyName')),
          );
          await tester.pumpAndSettle();
          expect(find.byType(ColumnsSelector), findsOneWidget);
          await openDesignerPreview(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
