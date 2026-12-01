import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/keyboard/keyboard.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/features/entries/entries_imports.dart';
import 'package:one_pos/features/entries/presentation/widgets/voucher_creation_form.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/branch_profit_import.dart'
    show BranchesBloc;

void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);
  const mobile = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  late VoucherFormControllers controllers;

  Future<void> pumpForm(WidgetTester tester) async {
    final generic = GenericDataSource(
      BaseApiConsumer(
        dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid')),
        retryDelay: Duration.zero,
      ),
    );
    final entries = EntriesDataSourceImpl(generic);
    final lookups = ReportsLookupDataSource(
      genericDataSource: generic,
      cache: LookupCache(),
    );
    controllers = VoucherFormControllers(
      amount: TextEditingController(),
      notes: TextEditingController(),
      checkNumber: TextEditingController(),
      discount: TextEditingController(),
    );
    addTearDown(() {
      controllers.amount.dispose();
      controllers.notes.dispose();
      controllers.checkNumber.dispose();
      controllers.discount.dispose();
    });
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1000, 1600),
        builder: (_, __) => MaterialApp(
          builder: (context, child) => AppKeyboardScope(child: child!),
          home: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => MainAccountsBloc(dataSource: entries),
              ),
              BlocProvider(
                create: (_) => FillAccountsBloc(dataSource: entries),
              ),
              BlocProvider(create: (_) => BranchesBloc(dataSource: lookups)),
              BlocProvider(create: (_) => CurrenciesBloc(dataSource: lookups)),
            ],
            child: Scaffold(
              body: VoucherCreationForm(
                form: VoucherFormState(selectedDate: DateTime(2026, 11, 24)),
                controllers: controllers,
                onChanged: (_) {},
                onVoucherTypeChanged: (_) {},
                onPersonAccountSelected: (_) {},
                onReloadMainAccounts: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder fieldOf(TextEditingController c) => find.byWidgetPredicate(
    (w) => w is TextField && identical(w.controller, c),
  );

  bool focused(WidgetTester tester, TextEditingController c) =>
      tester.widget<TextField>(fieldOf(c)).focusNode!.hasFocus;

  Rect boxOf(WidgetTester tester, TextEditingController c) => tester.getRect(
    find.ancestor(of: fieldOf(c), matching: find.byType(Container)).first,
  );

  testWidgets(
    'one tap anywhere in the amount box focuses it, even its edge',
    (tester) async {
      await pumpForm(tester);
      final box = boxOf(tester, controllers.amount);
      await tester.tapAt(box.centerLeft + const Offset(4, 0));
      await tester.pump();
      expect(focused(tester, controllers.amount), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);

      final discount = boxOf(tester, controllers.discount);
      await tester.tapAt(discount.centerRight - const Offset(4, 0));
      await tester.pump();
      expect(focused(tester, controllers.discount), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    },
    variant: mobile,
  );

  testWidgets('amount keeps its decimal keyboard; Next skips the selectors', (
    tester,
  ) async {
    await pumpForm(tester);
    final amount = tester.widget<TextField>(fieldOf(controllers.amount));
    expect(
      amount.keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    expect(amount.textInputAction, TextInputAction.next);

    await tester.tap(fieldOf(controllers.amount));
    await tester.pump();
    await tester.enterText(fieldOf(controllers.amount), '150.5');
    tester.testTextInput.log.clear();

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(focused(tester, controllers.discount), isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(focused(tester, controllers.notes), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(controllers.amount.text, '150.5');

    final notes = tester.widget<TextField>(fieldOf(controllers.notes));
    expect(notes.maxLines, 3);
    expect(notes.textInputAction, isNull);
  }, variant: mobile);

  testWidgets('tapping a label closes the keyboard and keeps the value', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(fieldOf(controllers.amount));
    await tester.pump();
    await tester.enterText(fieldOf(controllers.amount), '42');

    await tester.tapAt(
      tester.getTopLeft(fieldOf(controllers.amount)) - const Offset(0, 40),
    );
    await tester.pump();

    expect(focused(tester, controllers.amount), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(controllers.amount.text, '42');
  }, variant: mobile);

  testWidgets('iPhone decimal pad: the bar offers Next and Done', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(fieldOf(controllers.amount));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();

    expect(find.byType(KeyboardAccessoryBar), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keyboard_accessory_next')));
    await tester.pump();
    expect(focused(tester, controllers.discount), isTrue);

    await tester.tap(find.byKey(const ValueKey('keyboard_accessory_done')));
    await tester.pump();
    expect(focused(tester, controllers.discount), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  }, variant: iOS);
}
