import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/screens/receipt_designer_screen.dart';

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
    final cubit = ReceiptDesignerBloc(store);
    await cubit.dispatch(ReceiptDesignerLoadRequested());
    addTearDown(cubit.close);

    await cubit.dispatch(
      ReceiptDesignerPaperWidthChanged(ReceiptPaperWidth.mm58),
    );
    await cubit.dispatch(ReceiptDesignerVisibilityToggled('companyPhone'));
    final rowOfDate = cubit.state.draft.rows.firstWhere(
      (r) => r.elements.any((e) => e.id == 'invoiceDateTime'),
    );
    await cubit.dispatch(ReceiptDesignerRowColumnCountChanged(rowOfDate.id, 2));
    await cubit.dispatch(
      ReceiptDesignerElementMoved('invoiceNumber', rowOfDate.id, 1),
    );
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

    await tester.tap(find.byKey(const ValueKey('designer_save_button')));
    await tester.pumpAndSettle();

    final printed = store.loadActive();
    expect(printed.encode(), designed.encode());
    expect(printed.paperWidth, ReceiptPaperWidth.mm58);
    expect(printed.encode(), isNot(ReceiptTemplate.defaultTemplate().encode()));
  });
}
