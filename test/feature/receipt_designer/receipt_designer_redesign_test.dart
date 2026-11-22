import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/constant/app_colors.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_branding.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/receipt_designer_screen.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/columns_selector.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/designer_header.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/protected_branding_tile.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/receipt_paper.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/row_editor_card.dart';

/// Widget tests for the redesigned Receipt Designer (elements + live preview).
class _FailingKv implements KeyValueStore {
  @override
  String? read(String key) => null;
  @override
  Future<void> write(String key, String value) async =>
      throw Exception('disk full');
  @override
  Future<void> delete(String key) async {}
}

ReceiptDesignerCubit _cubit({KeyValueStore? kv, ReceiptTemplate? seed}) {
  final store = ReceiptTemplateStore(
    kv: kv ?? InMemoryKeyValueStore(),
    companyKey: () => 'test',
  );
  // Seed the active template through the store (the in-memory write lands
  // synchronously, before activate's first await completes).
  if (seed != null) store.activate(seed);
  return ReceiptDesignerCubit(store)..load();
}

/// Classic layout matching the mockup's element list.
final _classic = ReceiptTemplate(
  rows: ReceiptTemplate.migrateElements(const [
    ReceiptElement(id: 'title', type: ReceiptElementType.invoiceTitle),
    ReceiptElement(id: 'num', type: ReceiptElementType.invoiceNumber),
    ReceiptElement(id: 'date', type: ReceiptElementType.invoiceDateTime),
    ReceiptElement(id: 'logo', type: ReceiptElementType.companyLogo),
    ReceiptElement(id: 'cust', type: ReceiptElementType.customer),
    ReceiptElement(id: 'table', type: ReceiptElementType.productsTable),
    ReceiptElement(id: 'total', type: ReceiptElementType.total, bold: true),
  ]),
);

Future<void> _pump(
  WidgetTester tester,
  ReceiptDesignerCubit cubit, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final widget = EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
    path: 'assets/translation',
    fallbackLocale: const Locale('ar'),
    startLocale: locale,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        home: BlocProvider.value(
          value: cubit,
          child: const ReceiptDesignerView(),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    await tester.pumpWidget(widget);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> _openPreview(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.receipt_long_outlined));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Elements tab', () {
    testWidgets('columns selector shows only inside the selected row', (
      tester,
    ) async {
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);

      expect(find.byType(ColumnsSelector), findsNothing);
      await tester.tap(find.byKey(const ValueKey('element_line_num')));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedId, 'num');
      expect(find.byType(ColumnsSelector), findsOneWidget);

      // selecting another row collapses the first
      await tester.tap(find.byKey(const ValueKey('element_line_date')));
      await tester.pumpAndSettle();
      expect(find.byType(ColumnsSelector), findsOneWidget);
      final card = tester.widget<RowEditorCard>(
        find.ancestor(
          of: find.byType(ColumnsSelector),
          matching: find.byType(RowEditorCard),
        ),
      );
      expect(card.row.elements.single.id, 'date');

      // pills drive the existing 1–4 column operation
      await tester.tap(find.byKey(const ValueKey('columns_pill_3')));
      await tester.pumpAndSettle();
      final row = cubit.state.draft.rows.firstWhere(
        (r) => r.elements.any((e) => e.id == 'date'),
      );
      expect(row.columns.length, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hidden element: eye-off, neutral tile, dimmed', (
      tester,
    ) async {
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);

      await tester.tap(find.byKey(const ValueKey('element_eye_cust')));
      await tester.pumpAndSettle();
      expect(
        cubit.state.draft.elements.firstWhere((e) => e.id == 'cust').visible,
        isFalse,
      );

      final eye = find.byKey(const ValueKey('element_eye_cust'));
      expect(
        find.descendant(
          of: eye,
          matching: find.byIcon(Icons.visibility_off_outlined),
        ),
        findsOneWidget,
      );
      final tile = tester.widget<Container>(
        find.byKey(const ValueKey('element_tile_cust')),
      );
      expect((tile.decoration! as BoxDecoration).color, AppColors.line);
      final dimmed = tester.widgetList<Opacity>(
        find.ancestor(
          of: find.byKey(const ValueKey('element_tile_cust')),
          matching: find.byType(Opacity),
        ),
      );
      expect(dimmed.any((o) => o.opacity < 1), isTrue);
      expect(cubit.state.dirty, isTrue);
    });

    testWidgets('TheOne tile: last, no handle / eye / menu, not reorderable', (
      tester,
    ) async {
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit, size: const Size(390, 1400));

      final tile = find.byType(ProtectedBrandingTile);
      expect(tile, findsOneWidget);
      expect(find.text(ReceiptBranding.poweredBy), findsOneWidget);
      for (final t in [
        ReorderableDragStartListener,
        IconButton,
        PopupMenuButton<String>,
        Switch,
      ]) {
        expect(
          find.descendant(of: tile, matching: find.byType(t)),
          findsNothing,
          reason: 'TheOne tile must not contain $t',
        );
      }
      // Not a reorderable item: it is the list footer, after every row card.
      final lastCard = find.byType(RowEditorCard).last;
      expect(
        tester.getTopLeft(tile).dy,
        greaterThan(tester.getBottomLeft(lastCard).dy),
      );

      // Moving a row "to the end" keeps the tile last and keeps all rows.
      final n = cubit.state.draft.rows.length;
      cubit.reorderRows(0, n);
      await tester.pumpAndSettle();
      expect(cubit.state.draft.rows.length, n);
      expect(
        tester.getTopLeft(tile).dy,
        greaterThan(tester.getBottomLeft(find.byType(RowEditorCard).last).dy),
      );
    });

    testWidgets('add-element bar is pinned below the list', (tester) async {
      final cubit = _cubit();
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      final bar = tester.getRect(
        find.byKey(const ValueKey('add_element_button')),
      );
      final list = tester.getRect(
        find.byKey(const ValueKey('designer_rows_list')),
      );
      expect(bar.top, greaterThanOrEqualTo(list.bottom - 0.5));
    });
  });

  group('Save status', () {
    testWidgets('disabled when clean → unsaved → saved', (tester) async {
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);

      ButtonStyleButton save() => tester.widget<ButtonStyleButton>(
        find.byKey(const ValueKey('designer_save_button')),
      );
      expect(save().onPressed, isNull);
      expect(find.byKey(const ValueKey('save_status_saved')), findsOneWidget);

      cubit.toggleVisibility('num');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_unsaved')), findsOneWidget);
      expect(save().onPressed, isNotNull);

      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('designer_save_button')));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_saved')), findsOneWidget);
      expect(cubit.state.dirty, isFalse);
    });

    testWidgets('a failing save shows "Save failed", stays retryable', (
      tester,
    ) async {
      final cubit = _cubit(kv: _FailingKv());
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      cubit.toggleVisibility('companyName');
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('designer_save_button')));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('save_status_failed')), findsOneWidget);
      expect(cubit.state.dirty, isTrue); // no fake success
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
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      await _openPreview(tester);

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
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      await _openPreview(tester);
      final before = tester.getSize(find.byType(ReceiptPaper)).width;
      await tester.tap(find.byKey(const ValueKey('zoom_out')));
      await tester.pumpAndSettle();
      expect(find.text('90%'), findsOneWidget);
      expect(tester.getSize(find.byType(ReceiptPaper)).width, lessThan(before));
    });

    testWidgets('tapping an element in the preview selects it', (tester) async {
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      await _openPreview(tester);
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
      final cubit = _cubit(seed: _classic);
      addTearDown(cubit.close);
      await _pump(tester, cubit);
      await _openPreview(tester);
      expect(find.byKey(const ValueKey('receipt_el_cust')), findsOneWidget);
      cubit.toggleVisibility('cust');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('receipt_el_cust')), findsNothing);
    });
  });

  group('Locales and sizes', () {
    for (final loc in const [Locale('ar'), Locale('en'), Locale('fr')]) {
      for (final size in const [Size(320, 640), Size(1024, 1366)]) {
        testWidgets('${loc.languageCode} @ ${size.width.toInt()}w: both tabs '
            'lay out', (tester) async {
          final cubit = _cubit();
          addTearDown(cubit.close);
          await _pump(tester, cubit, size: size, locale: loc);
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
          await _openPreview(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
