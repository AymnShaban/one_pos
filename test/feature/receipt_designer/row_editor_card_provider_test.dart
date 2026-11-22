import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/widgets/row_editor_card.dart';

/// Regression test for the ProviderNotFoundException that occurred when
/// RowEditorCard did `context.read<ReceiptDesignerCubit>()`: ReorderableListView
/// rebuilds the dragged row inside the root Overlay (above the screen's
/// BlocProvider), where the lookup threw. The card now takes the cubit as a
/// constructor dependency, so it must build correctly with NO ancestor provider.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ReceiptDesignerCubit makeCubit() => ReceiptDesignerCubit(
    ReceiptTemplateStore(kv: InMemoryKeyValueStore(), companyKey: () => 'test'),
  )..load();

  Future<void> pumpCard(
    WidgetTester tester,
    ReceiptRow row,
    ReceiptDesignerCubit cubit,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final widget = EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translation',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('en'),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          // Deliberately NO BlocProvider<ReceiptDesignerCubit> in the tree.
          home: Scaffold(
            body: SingleChildScrollView(
              child: RowEditorCard(
                row: row,
                index: 0,
                selectedId: null,
                cubit: cubit,
                onEdit: (_) {},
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

  testWidgets('single-column row builds with no ancestor BlocProvider', (
    tester,
  ) async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await pumpCard(tester, cubit.state.draft.rows.first, cubit);

    expect(tester.takeException(), isNull);
    expect(find.byType(RowEditorCard), findsOneWidget);
  });

  testWidgets('multi-column row builds with no ancestor BlocProvider', (
    tester,
  ) async {
    final cubit = makeCubit();
    addTearDown(cubit.close);
    final rowId = cubit.state.draft.rows.first.id;
    cubit.setRowColumnCount(rowId, 3); // exercise the column layout path
    final row = cubit.state.draft.rows.firstWhere((r) => r.id == rowId);
    await pumpCard(tester, row, cubit);

    expect(tester.takeException(), isNull);
    expect(find.byType(RowEditorCard), findsOneWidget);
  });
}
