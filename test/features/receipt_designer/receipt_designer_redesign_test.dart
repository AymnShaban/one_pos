import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/constants/app_colors.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_branding.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/columns_selector.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/protected_branding_tile.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/row_editor_card.dart';
import 'receipt_designer_redesign_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Elements tab', () {
    testWidgets('columns selector shows only inside the selected row', (
      tester,
    ) async {
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);

      expect(find.byType(ColumnsSelector), findsNothing);
      await tester.tap(find.byKey(const ValueKey('element_line_num')));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedId, 'num');
      expect(find.byType(ColumnsSelector), findsOneWidget);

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
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);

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
      final cubit = designerBloc(seed: classicTemplate);
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit, size: const Size(390, 1400));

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
      final lastCard = find.byType(RowEditorCard).last;
      expect(
        tester.getTopLeft(tile).dy,
        greaterThan(tester.getBottomLeft(lastCard).dy),
      );

      final n = cubit.state.draft.rows.length;
      await cubit.dispatch(ReceiptDesignerRowsReordered(0, n));
      await tester.pumpAndSettle();
      expect(cubit.state.draft.rows.length, n);
      expect(
        tester.getTopLeft(tile).dy,
        greaterThan(tester.getBottomLeft(find.byType(RowEditorCard).last).dy),
      );
    });

    testWidgets('add-element bar is pinned below the list', (tester) async {
      final cubit = designerBloc();
      addTearDown(cubit.close);
      await pumpDesigner(tester, cubit);
      final bar = tester.getRect(
        find.byKey(const ValueKey('add_element_button')),
      );
      final list = tester.getRect(
        find.byKey(const ValueKey('designer_rows_list')),
      );
      expect(bar.top, greaterThanOrEqualTo(list.bottom - 0.5));
    });
  });
}
