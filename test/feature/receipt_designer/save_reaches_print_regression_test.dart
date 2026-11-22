import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';
import 'package:one_pos/feature/main/receipt_designer/presentation/receipt_designer_screen.dart';

/// KEY REGRESSION (Problem 1): pressing the designer's **Save** button must
/// change what the print path loads. Before the fix, Save wrote only the
/// draft key while printing read the active key, so this test failed: the
/// print side still saw the default layout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Save in the designer UI → print side loads the saved layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'acme',
    );
    final cubit = ReceiptDesignerCubit(store)..load();
    addTearDown(cubit.close);

    // Edit like a user: 58mm, hide an element, put two elements side by side.
    cubit.setPaperWidth(ReceiptPaperWidth.mm58);
    cubit.toggleVisibility('companyPhone');
    final rowOfDate = cubit.state.draft.rows.firstWhere(
      (r) => r.elements.any((e) => e.id == 'invoiceDateTime'),
    );
    cubit.setRowColumnCount(rowOfDate.id, 2);
    cubit.moveElement('invoiceNumber', rowOfDate.id, 1);
    final designed = cubit.state.draft;

    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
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
              home: BlocProvider.value(
                value: cubit,
                child: const ReceiptDesignerView(),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('designer_save_button')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    // What the print sheet loads (PrintReceiptSheet → store.loadActive()).
    final printed = store.loadActive();
    expect(printed.encode(), designed.encode());
    expect(printed.paperWidth, ReceiptPaperWidth.mm58);
    expect(
      printed.encode(),
      isNot(ReceiptTemplate.defaultTemplate().encode()),
    );
  });
}
