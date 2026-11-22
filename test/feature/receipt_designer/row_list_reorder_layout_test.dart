import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/row_editor_card.dart';

/// Regression for "Null check operator used on a null value" thrown in
/// ReorderableListView's paint(): RowEditorCard wrapped its columns in
/// IntrinsicHeight, but each chip uses a LayoutBuilder, which cannot report
/// intrinsic sizes → the card was never laid out (size: MISSING) and the
/// viewport crashed painting it. This mirrors the screen's list exactly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ReceiptDesignerCubit makeCubit() => ReceiptDesignerCubit(
    ReceiptTemplateStore(kv: InMemoryKeyValueStore(), companyKey: () => 't'),
  )..load();

  Future<void> pumpList(
    WidgetTester tester,
    ReceiptDesignerCubit cubit,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final widget = EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translation',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: Scaffold(
            body: BlocBuilder<ReceiptDesignerCubit, ReceiptDesignerState>(
              bloc: cubit,
              builder: (context, s) => Column(
                children: [
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          itemCount: s.draft.rows.length,
                          // ignore: deprecated_member_use
                          onReorder: cubit.reorderRows,
                          itemBuilder: (context, i) => Padding(
                            key: ValueKey(s.draft.rows[i].id),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RowEditorCard(
                              row: s.draft.rows[i],
                              index: i,
                              selectedId: s.selectedId,
                              cubit: cubit,
                              onEdit: (_) {},
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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

  for (final device in const [
    ('phone', Size(411, 891)),
    ('tablet portrait', Size(800, 1280)),
    ('tablet landscape', Size(1280, 800)),
  ]) {
    testWidgets('${device.$1}: list lays out and paints (1–4 column rows)', (
      tester,
    ) async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      final rows = cubit.state.draft.rows;
      cubit.setRowColumnCount(rows[0].id, 2);
      cubit.setRowColumnCount(rows[4].id, 4); // includes empty columns
      await pumpList(tester, cubit, device.$2);
      expect(tester.takeException(), isNull);
      expect(find.byType(RowEditorCard), findsWidgets);
    });
  }

  testWidgets('single-row list renders', (tester) async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    final keep = cubit.state.draft.rows.first.id;
    for (final r in cubit.state.draft.rows.skip(1).toList()) {
      for (final e in r.elements) {
        cubit.removeElement(e.id);
      }
    }
    expect(cubit.state.draft.rows.single.id, keep);
    await pumpList(tester, cubit, const Size(411, 891));
    expect(tester.takeException(), isNull);
    expect(find.byType(RowEditorCard), findsOneWidget);
  });

  test('reorderRows moves rows down and up without losing any', () {
    final cubit = makeCubit();
    final ids = cubit.state.draft.rows.map((r) => r.id).toList();
    // Down: ReorderableListView reports newIndex past the removed slot.
    cubit.reorderRows(0, 3);
    var now = cubit.state.draft.rows.map((r) => r.id).toList();
    expect(now.sublist(0, 3), [ids[1], ids[2], ids[0]]);
    // Up.
    cubit.reorderRows(2, 0);
    now = cubit.state.draft.rows.map((r) => r.id).toList();
    expect(now, ids);
    expect(now.toSet().length, ids.length);
    // The Default Invoice style survives edits.
    expect(cubit.state.draft.style, ReceiptStyle.modern);
    cubit.close();
  });
}
