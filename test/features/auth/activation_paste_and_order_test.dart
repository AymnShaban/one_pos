import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/localization/locale_rebuild_scope.dart';
import 'package:one_pos/features/auth/presentation/manager/activation_bloc/activation_bloc.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/auth/presentation/manager/activation_code_parser.dart';
import 'package:one_pos/features/auth/data/models/activation_model.dart';
import 'package:one_pos/features/auth/presentation/screens/activation_screen.dart';
import 'package:one_pos/features/auth/presentation/widgets/activation_instructions_card.dart';
import 'package:one_pos/features/auth/presentation/widgets/auth_ui/language_button.dart';
import 'package:one_pos/features/support/presentation/screens/faq_screen.dart';
import 'package:one_pos/features/support/presentation/screens/support_screen.dart';
import '../../helpers/pump_app.dart' show currentLocale, pumpUntilReady;

class _FakeAuthDataSource implements AuthDataSource {
  int calls = 0;
  List<String> lastKeys = const [];

  @override
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async {
    calls++;
    lastKeys = [key1, key2, key3, key4];
    return Left(AuthFailure(message: 'auth.invalid_activation_code'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestActivationBloc extends ActivationBloc {
  _TestActivationBloc(AuthDataSource ds) : super(dataSource: ds);

  @override
  Future<void> initDevice(BuildContext context) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final binding = TestWidgetsFlutterBinding.instance;

  group('parsePastedActivationCode', () {
    void expectGroups(String raw, List<String> groups, PastedCodeStatus s) {
      final r = parsePastedActivationCode(raw);
      expect(r.status, s, reason: raw);
      expect(r.groups, groups, reason: raw);
    }

    test('plain complete code', () {
      expectGroups('7283A9D98F38D43S', [
        '7283',
        'A9D9',
        '8F38',
        'D43S',
      ], PastedCodeStatus.complete);
    });
    test('with hyphens', () {
      expectGroups('7283-9D98-F38D-43SA', [
        '7283',
        '9D98',
        'F38D',
        '43SA',
      ], PastedCodeStatus.complete);
    });
    test('with spaces / tabs / new lines, lowercase is upper-cased', () {
      expectGroups(' 7283 9d98\tf38d\n43sa ', [
        '7283',
        '9D98',
        'F38D',
        '43SA',
      ], PastedCodeStatus.complete);
    });
    test('empty, null and separators only', () {
      for (final raw in [null, '', '   ', ' - - ']) {
        expect(parsePastedActivationCode(raw).status, PastedCodeStatus.empty);
      }
    });
    test('invalid characters are rejected, not stripped', () {
      for (final raw in [
        '7283_9D98',
        '7283.9D98.F38D.43SA',
        'ABCD-١٢٣٤',
        'كود',
      ]) {
        final r = parsePastedActivationCode(raw);
        expect(r.status, PastedCodeStatus.invalidCharacters, reason: raw);
        expect(r.groups, isEmpty);
      }
    });
    test('excess characters are rejected, never truncated', () {
      final r = parsePastedActivationCode('7283-9D98-F38D-43SA-X');
      expect(r.status, PastedCodeStatus.tooLong);
      expect(r.groups, isEmpty);
    });
    test('incomplete code keeps logical groups', () {
      expectGroups('7283-9D98-F', [
        '7283',
        '9D98',
        'F',
      ], PastedCodeStatus.incomplete);
    });
    test('barcode/NFC parser is unchanged', () {
      expect(parseActivationCode('7283 9d98 f38d 43sa'), '7283-9D98-F38D-43SA');
      expect(parseActivationCode('123'), isNull);
    });
  });

  String? clipboardText;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    clipboardText = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          return clipboardText == null ? null : {'text': clipboardText};
        }
        return null;
      },
    );
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  Future<(ActivationBloc, _FakeAuthDataSource)> pumpScreen(
    WidgetTester tester,
    Locale locale,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ds = _FakeAuthDataSource();
    final bloc = _TestActivationBloc(ds);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
          path: 'assets/translation',
          fallbackLocale: const Locale('ar'),
          startLocale: locale,
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              builder: (context, child) => LocaleRebuildScope(child: child!),
              home: BlocProvider<ActivationBloc>.value(
                value: bloc,
                child: const ActivationScreen(),
              ),
            ),
          ),
        ),
      );
    });
    await pumpUntilReady(
      tester,
      () => find.byType(ActivationScreen).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    return (bloc, ds);
  }

  List<String> keys(ActivationBloc b) => [
    b.key1Controller.text,
    b.key2Controller.text,
    b.key3Controller.text,
    b.key4Controller.text,
  ];

  List<double> segmentXs(WidgetTester tester) {
    final f = find.byType(TextFormField);
    return [for (var i = 0; i < 4; i++) tester.getCenter(f.at(i)).dx];
  }

  Future<void> tapPaste(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.content_paste_rounded));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
  }

  const cases = {
    'ar': (rtl: true, instructions: 'كيفية الحصول على كود التفعيل؟'),
    'en': (rtl: false, instructions: 'How can I get an activation code?'),
    'fr': (rtl: false, instructions: 'Comment obtenir un code d’activation ?'),
  };

  for (final entry in cases.entries) {
    final lang = entry.key;
    final rtl = entry.value.rtl;

    group('[$lang]', () {
      testWidgets('KEY 1 on the ${rtl ? 'right' : 'left'}; segment text LTR', (
        tester,
      ) async {
        await pumpScreen(tester, Locale(lang));
        final xs = segmentXs(tester);
        final sorted = [...xs]..sort();
        expect(xs, rtl ? sorted.reversed.toList() : sorted);
        final editables = find.byType(EditableText);
        for (var i = 0; i < 4; i++) {
          expect(
            tester.widget<EditableText>(editables.at(i)).textDirection,
            TextDirection.ltr,
          );
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('typing starts at KEY 1 and moves to KEY 2', (tester) async {
        final (bloc, ds) = await pumpScreen(tester, Locale(lang));
        final f = find.byType(TextFormField);
        await tester.enterText(f.at(0), 'ABCD');
        await tester.pump();
        expect(bloc.focusNode2.hasFocus, isTrue);
        await tester.enterText(f.at(1), 'EFGH');
        await tester.enterText(f.at(2), 'IJKL');
        await tester.enterText(f.at(3), 'MNOP');
        await submit(tester);
        expect(ds.lastKeys, ['ABCD', 'EFGH', 'IJKL', 'MNOP']);
      });

      testWidgets('paste fills logical order; API gets the original code', (
        tester,
      ) async {
        final (bloc, ds) = await pumpScreen(tester, Locale(lang));
        clipboardText = '7283 9D98-F38D 43SA';
        await tapPaste(tester);
        expect(keys(bloc), ['7283', '9D98', 'F38D', '43SA']);
        final k1 = tester.getCenter(find.text('7283')).dx;
        final k4 = tester.getCenter(find.text('43SA')).dx;
        expect(rtl ? k1 > k4 : k1 < k4, isTrue);
        await submit(tester);
        expect(ds.calls, 1);
        expect(ds.lastKeys, ['7283', '9D98', 'F38D', '43SA']);
        expect(ds.lastKeys.join(), '72839D98F38D43SA');
      });

      testWidgets('instructions are shown', (tester) async {
        await pumpScreen(tester, Locale(lang));
        expect(find.byType(ActivationInstructionsCard), findsOneWidget);
        expect(find.text(entry.value.instructions), findsOneWidget);
      });
    });
  }

  group('paste edge cases (ar)', () {
    testWidgets('valid code → complete state', (tester) async {
      final (bloc, _) = await pumpScreen(tester, const Locale('ar'));
      clipboardText = '7283-9D98-F38D-43SA';
      await tapPaste(tester);
      expect(keys(bloc), ['7283', '9D98', 'F38D', '43SA']);
      expect(find.text('الكود مكتمل'), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNotNull,
      );
    });

    testWidgets('empty clipboard → message, fields untouched', (tester) async {
      final (bloc, _) = await pumpScreen(tester, const Locale('ar'));
      clipboardText = null;
      await tapPaste(tester);
      expect(find.text('لا يوجد كود لنسخه.'), findsOneWidget);
      expect(keys(bloc), ['', '', '', '']);
    });

    testWidgets('invalid characters → error, existing input kept', (
      tester,
    ) async {
      final (bloc, _) = await pumpScreen(tester, const Locale('ar'));
      await tester.enterText(find.byType(TextFormField).at(0), 'AB12');
      clipboardText = '7283_9D98_F38D_43SA';
      await tapPaste(tester);
      expect(find.textContaining('رموز غير صالحة'), findsOneWidget);
      expect(keys(bloc), ['AB12', '', '', '']);
    });

    testWidgets('excess characters → error, nothing pasted', (tester) async {
      final (bloc, _) = await pumpScreen(tester, const Locale('ar'));
      clipboardText = '7283-9D98-F38D-43SA-99';
      await tapPaste(tester);
      expect(find.textContaining('أطول من كود التفعيل'), findsOneWidget);
      expect(keys(bloc), ['', '', '', '']);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
    });

    testWidgets('incomplete code → partial fill, focus, button disabled', (
      tester,
    ) async {
      final (bloc, ds) = await pumpScreen(tester, const Locale('ar'));
      bloc.pasteFullCode('AAAA-BBBB-CCCC-DDDD');
      await tester.pump();
      clipboardText = '7283-9D98-F';
      await tapPaste(tester);
      expect(keys(bloc), ['7283', '9D98', 'F', '']);
      expect(bloc.focusNode3.hasFocus, isTrue);
      expect(
        find.text('تم لصق جزء من الكود، أكمل باقي الخانات.'),
        findsOneWidget,
      );
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      expect(ds.calls, 0);
    });
  });

  testWidgets('ar → en reorders visually, code unchanged', (tester) async {
    final (bloc, ds) = await pumpScreen(tester, const Locale('ar'));
    clipboardText = '72839D98F38D43SA';
    await tapPaste(tester);
    final before = segmentXs(tester);
    final from = currentLocale(tester);
    await tester.runAsync(() => tester.tap(find.byType(LanguageButton)));
    await pumpUntilReady(tester, () => currentLocale(tester) != from);
    await tester.pumpAndSettle();
    final after = segmentXs(tester);
    expect(before.first > before.last, isTrue);
    expect(after.first < after.last, isTrue);
    expect(keys(bloc), ['7283', '9D98', 'F38D', '43SA']);
    await submit(tester);
    expect(ds.lastKeys, ['7283', '9D98', 'F38D', '43SA']);
  });

  group('Support section', () {
    const texts = {
      'ar': ['هل لديك استفسار؟', 'تواصل مع الدعم الفني', 'الأسئلة الشائعة'],
      'en': [
        'Have a question?',
        'Contact Support',
        'Frequently Asked Questions',
      ],
      'fr': [
        'Vous avez une question ?',
        'Contacter le support',
        'Questions fréquentes',
      ],
    };
    for (final e in texts.entries) {
      testWidgets('texts in ${e.key}', (tester) async {
        await pumpScreen(tester, Locale(e.key));
        for (final t in e.value) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        expect(find.text('محتاج مساعدة؟'), findsNothing);
        expect(find.text('تحتاج مساعدة؟'), findsNothing);
      });
    }

    testWidgets('Contact Support → SupportScreen, FAQ → FaqScreen', (
      tester,
    ) async {
      await pumpScreen(tester, const Locale('en'));
      const support = ValueKey('activation_help_support_button');
      const faq = ValueKey('activation_help_faq_button');

      await tester.ensureVisible(find.byKey(support));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(support));
      await tester.pumpAndSettle();
      expect(find.byType(SupportScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(SupportScreen))).pop();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(faq));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(faq));
      await tester.pumpAndSettle();
      expect(find.byType(FaqScreen), findsOneWidget);
    });
  });
}
