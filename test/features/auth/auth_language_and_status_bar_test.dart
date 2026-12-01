import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/localization/locale_rebuild_scope.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/core/theme/app_system_ui.dart';
import 'package:one_pos/features/auth/presentation/manager/activation_bloc/activation_bloc.dart';
import 'package:one_pos/features/auth/presentation/manager/log_in_bloc/log_in_bloc.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/auth/data/datasources/login_data_source.dart';
import 'package:one_pos/features/auth/data/models/activation_model.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/auth/presentation/screens/activation_screen.dart';
import 'package:one_pos/features/auth/presentation/screens/login_screen.dart';
import 'package:one_pos/features/auth/presentation/widgets/auth_ui/language_button.dart';
import '../../helpers/pump_app.dart' show currentLocale, pumpUntilReady;

class _FakeAuthDataSource implements AuthDataSource {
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
  }) async => Left(AuthFailure(message: 'auth.invalid_activation_code'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestActivationBloc extends ActivationBloc {
  _TestActivationBloc() : super(dataSource: _FakeAuthDataSource());

  @override
  Future<void> initDevice(BuildContext context) async {}
}

class _FakeLoginDataSource implements LoginDataSource {
  @override
  Future<Either<Failure, UserModel>> login({
    required String userName,
    required String password,
    required bool rememberMe,
  }) async => Left(AuthFailure(message: 'x'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _appBuilder(BuildContext context, Widget? child) =>
    AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.appDefault,
      child: LocaleRebuildScope(child: child!),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    PackageInfo.setMockInitialValues(
      appName: 'One POS',
      packageName: 'com.example.onepos',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    if (!GetIt.I.isRegistered<HiveServiceImpl>()) {
      GetIt.I.registerSingleton<HiveServiceImpl>(HiveServiceImpl.instance);
    }
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(
    WidgetTester tester,
    Widget home, {
    Locale? startLocale = const Locale('ar'),
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final widget = EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translation',
      fallbackLocale: const Locale('ar'),
      startLocale: startLocale,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          builder: _appBuilder,
          home: home,
        ),
      ),
    );
    await tester.runAsync(() => tester.pumpWidget(widget));
    await pumpUntilReady(
      tester,
      () => find.byWidget(home).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
  }

  Future<void> switchLanguage(WidgetTester tester) async {
    final from = currentLocale(tester);
    await tester.runAsync(() => tester.tap(find.byType(LanguageButton)));
    await pumpUntilReady(tester, () => currentLocale(tester) != from);
    await tester.pumpAndSettle();
  }

  TextDirection directionOf(WidgetTester tester, Type screen) =>
      Directionality.of(tester.element(find.byType(screen)));

  Future<String?> savedLocale() async =>
      (await SharedPreferences.getInstance()).getString('locale');

  SystemUiOverlayStyle? statusBarStyle(WidgetTester tester) {
    final layer = tester.binding.renderViews.first.debugLayer!;
    return layer.find<SystemUiOverlayStyle>(const Offset(195, 1));
  }

  group('Activation – language switch', () {
    Future<ActivationBloc> pumpActivation(
      WidgetTester tester, {
      Locale locale = const Locale('ar'),
    }) async {
      final bloc = _TestActivationBloc();
      await pumpApp(
        tester,
        BlocProvider<ActivationBloc>.value(
          value: bloc,
          child: const ActivationScreen(),
        ),
        startLocale: locale,
      );
      return bloc;
    }

    testWidgets('Arabic → English keeps code, focus, LTR segments; persists', (
      tester,
    ) async {
      final bloc = await pumpActivation(tester);
      expect(find.text('English'), findsOneWidget);
      expect(directionOf(tester, ActivationScreen), TextDirection.rtl);
      expect(find.text('أدخل كود التفعيل'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'A7K2');
      await tester.enterText(fields.at(1), '9XQ4');
      await tester.enterText(fields.at(2), 'M3');
      await tester.pump();
      expect(bloc.focusNode3.hasFocus, isTrue);

      await switchLanguage(tester);

      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('Enter Activation Code'), findsOneWidget);
      expect(directionOf(tester, ActivationScreen), TextDirection.ltr);
      expect(bloc.key1Controller.text, 'A7K2');
      expect(bloc.key2Controller.text, '9XQ4');
      expect(bloc.key3Controller.text, 'M3');
      expect(bloc.focusNode3.hasFocus, isTrue);
      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(await savedLocale(), 'en');
      expect(tester.takeException(), isNull);
    });

    testWidgets('English → Arabic; segments reorder (KEY 1 right), text LTR', (
      tester,
    ) async {
      final bloc = await pumpActivation(tester, locale: const Locale('en'));
      expect(find.text('العربية'), findsOneWidget);
      bloc.pasteFullCode('A7K2-9XQ4-M3TB-P8LZ');
      await tester.pump();

      await switchLanguage(tester);

      expect(find.text('English'), findsOneWidget);
      expect(find.text('أدخل كود التفعيل'), findsOneWidget);
      expect(directionOf(tester, ActivationScreen), TextDirection.rtl);
      final fields = find.byType(TextFormField);
      final editables = find.byType(EditableText);
      for (var i = 0; i < 4; i++) {
        expect(
          tester.widget<EditableText>(editables.at(i)).textDirection,
          TextDirection.ltr,
        );
      }
      final xs = [
        for (var i = 0; i < 4; i++) tester.getCenter(fields.at(i)).dx,
      ];
      expect(
        xs,
        orderedEquals([...xs]..sort((a, b) => b.compareTo(a))),
        reason: 'Arabic: KEY 1 is rightmost, KEY 4 leftmost',
      );
      expect(bloc.key1Controller.text, 'A7K2');
      expect(bloc.key4Controller.text, 'P8LZ');
      expect(find.text('الكود مكتمل'), findsOneWidget);
      expect(await savedLocale(), 'ar');
    });

    testWidgets('inline error survives the switch and is re-translated', (
      tester,
    ) async {
      final bloc = await pumpActivation(tester);
      bloc.pasteFullCode('A7K2-9XQ4-M3TB-P8LZ');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(find.text('كود تفعيل غير صالح'), findsOneWidget);

      await switchLanguage(tester);

      expect(find.text('Invalid activation code'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('Login – language switch', () {
    Future<void> pumpLogin(
      WidgetTester tester, {
      Locale locale = const Locale('ar'),
    }) async {
      await pumpApp(
        tester,
        BlocProvider(
          create: (_) => LoginBloc(loginDataSource: _FakeLoginDataSource()),
          child: const LoginScreen(),
        ),
        startLocale: locale,
      );
    }

    String fieldText(WidgetTester tester, int i) => tester
        .widget<EditableText>(find.byType(EditableText).at(i))
        .controller
        .text;

    bool obscured(WidgetTester tester) => tester
        .widget<EditableText>(find.byType(EditableText).at(1))
        .obscureText;

    testWidgets('Arabic → English keeps username, password, visibility', (
      tester,
    ) async {
      await pumpLogin(tester);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('اسم المستخدم'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'cashier1');
      await tester.enterText(find.byType(TextFormField).at(1), 's3cret');
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(obscured(tester), isFalse);

      await switchLanguage(tester);

      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(directionOf(tester, LoginScreen), TextDirection.ltr);
      expect(fieldText(tester, 0), 'cashier1');
      expect(fieldText(tester, 1), 's3cret');
      expect(obscured(tester), isFalse);
      expect(await savedLocale(), 'en');
      expect(tester.takeException(), isNull);
    });

    testWidgets('English → Arabic', (tester) async {
      await pumpLogin(tester, locale: const Locale('en'));
      expect(find.text('العربية'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'cashier1');

      await switchLanguage(tester);

      expect(find.text('English'), findsOneWidget);
      expect(find.text('اسم المستخدم'), findsOneWidget);
      expect(directionOf(tester, LoginScreen), TextDirection.rtl);
      expect(fieldText(tester, 0), 'cashier1');
      expect(await savedLocale(), 'ar');
    });
  });

  testWidgets('a saved language is restored on the next launch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await EasyLocalization.ensureInitialized();
    await pumpApp(
      tester,
      BlocProvider<ActivationBloc>.value(
        value: _TestActivationBloc(),
        child: const ActivationScreen(),
      ),
      startLocale: null,
    );
    expect(find.text('Enter Activation Code'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });

  group('Status bar', () {
    testWidgets('light icons on the blue screens, app default elsewhere, '
        'restored on back', (tester) async {
      final bloc = _TestActivationBloc();
      await pumpApp(
        tester,
        BlocProvider<ActivationBloc>.value(
          value: bloc,
          child: const ActivationScreen(),
        ),
      );
      expect(statusBarStyle(tester), AppSystemUi.onBrand);
      expect(AppSystemUi.onBrand.statusBarIconBrightness, Brightness.light);
      expect(AppSystemUi.onBrand.statusBarBrightness, Brightness.dark);

      final nav = tester.state<NavigatorState>(find.byType(Navigator));

      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: SizedBox.expand()),
        ),
      );
      await tester.pumpAndSettle();
      expect(statusBarStyle(tester), AppSystemUi.appDefault);

      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(appBar: AppBar(title: const Text('x'))),
        ),
      );
      await tester.pumpAndSettle();
      expect(statusBarStyle(tester)?.statusBarIconBrightness, Brightness.dark);

      nav.pop();
      await tester.pumpAndSettle();
      nav.pop();
      await tester.pumpAndSettle();
      expect(statusBarStyle(tester), AppSystemUi.onBrand);

      nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) => LoginBloc(loginDataSource: _FakeLoginDataSource()),
            child: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(statusBarStyle(tester), AppSystemUi.onBrand);
    });

    testWidgets(
      'header gradient extends behind the status bar, content below',
      (tester) async {
        tester.view.padding = const FakeViewPadding(top: 44);
        addTearDown(tester.view.resetPadding);
        await pumpApp(
          tester,
          BlocProvider(
            create: (_) => LoginBloc(loginDataSource: _FakeLoginDataSource()),
            child: const LoginScreen(),
          ),
        );
        expect(
          tester.getTopLeft(find.byType(LanguageButton)).dy,
          greaterThanOrEqualTo(44),
        );
        final header = find
            .byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).gradient != null,
            )
            .first;
        expect(tester.getTopLeft(header).dy, 0);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
