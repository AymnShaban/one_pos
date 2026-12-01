import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/screens/receipt_designer_screen.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/template_receipt_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ReceiptDesignerBloc> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 't',
    );
    final cubit = ReceiptDesignerBloc(store);
    await cubit.dispatch(ReceiptDesignerLoadRequested());
    addTearDown(cubit.close);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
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
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('presets change the layout setting and shrink/grow the preview', (
    tester,
  ) async {
    final cubit = await pump(tester);
    expect(
      find.byKey(const ValueKey('receipt_spacing_control')),
      findsOneWidget,
    );
    expect(find.text('Spacing between elements'), findsOneWidget);
    expect(cubit.state.draft.elementSpacing, ReceiptSpacing.normal);

    double previewHeight() =>
        tester.getSize(find.byType(TemplateReceiptView)).height;
    final normal = previewHeight();

    await tester.tap(find.byKey(const ValueKey('spacing_compact')));
    await tester.pumpAndSettle();
    expect(cubit.state.draft.elementSpacing, ReceiptSpacing.compact);
    expect(cubit.state.dirty, isTrue);
    final compact = previewHeight();

    await tester.tap(find.byKey(const ValueKey('spacing_relaxed')));
    await tester.pumpAndSettle();
    expect(cubit.state.draft.elementSpacing, ReceiptSpacing.relaxed);
    final relaxed = previewHeight();

    expect(compact, lessThan(normal));
    expect(normal, lessThan(relaxed));

    await tester.tap(find.byKey(const ValueKey('designer_save_button')));
    await tester.pumpAndSettle();
    expect(cubit.state.dirty, isFalse);
  });

  testWidgets('slider fine-tunes the value', (tester) async {
    final cubit = await pump(tester);
    final slider = tester.widget<Slider>(
      find.byKey(const ValueKey('spacing_slider')),
    );
    slider.onChanged!(5);
    await tester.pumpAndSettle();
    expect(cubit.state.draft.elementSpacing, 5);
    expect(find.text('5'), findsWidgets);
  });

  for (final locale in const [Locale('ar'), Locale('en'), Locale('fr')]) {
    for (final width in const [320.0, 1024.0]) {
      testWidgets(
        'lays out without overflow · ${locale.languageCode} · $width',
        (tester) async {
          await pump(tester, size: Size(width, 800), locale: locale);
          expect(
            find.byKey(const ValueKey('receipt_spacing_control')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
