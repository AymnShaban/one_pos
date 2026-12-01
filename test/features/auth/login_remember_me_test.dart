import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/localization/locale_rebuild_scope.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/auth/presentation/manager/log_in_bloc/log_in_bloc.dart';
import 'package:one_pos/features/auth/data/datasources/login_data_source.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/auth/presentation/screens/login_screen.dart';
import '../../helpers/pump_app.dart' show pumpUntilReady;

class _FakeAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> bodies = [];
  String token = 'jwt-1';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    bodies.add(Map<String, dynamic>.from(options.data as Map));
    return ResponseBody.fromString(
      jsonEncode(_user(7, token).toJson()),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

UserModel _user(int id, String token) => UserModel(
  userId: id,
  userName: 'u$id',
  fullUserName: 'User $id',
  token: token,
  fullAccess: false,
  showPrice: true,
  userBranchesList: const [],
);

class _RecordingLoginDataSource implements LoginDataSource {
  final List<bool> rememberMeValues = [];

  @override
  Future<Either<Failure, UserModel>> login({
    required String userName,
    required String password,
    required bool rememberMe,
  }) async {
    rememberMeValues.add(rememberMe);
    return Left(AuthFailure(message: 'x'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final hive = HiveServiceImpl.instance;
  late Directory tmp;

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
    tmp = await Directory.systemTemp.createTemp('remember_me_test');
    await HiveServiceImpl.initAt(tmp.path);
    if (!GetIt.I.isRegistered<HiveServiceImpl>()) {
      GetIt.I.registerSingleton<HiveServiceImpl>(hive);
    }
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  Future<void> restartApp() async {
    await Hive.close();
    await HiveServiceImpl.initAt(tmp.path);
  }

  group('Remember me → API + session', () {
    late _FakeAdapter adapter;
    late LoginDataSourceImpl dataSource;

    setUp(() async {
      await restartApp();
      await hive.clearSession();
      adapter = _FakeAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
        ..httpClientAdapter = adapter;
      dataSource = LoginDataSourceImpl(
        BaseApiConsumer(dio: dio, maxRetries: 0),
      );
    });

    Future<void> login(bool rememberMe, {String token = 'jwt-1'}) async {
      adapter.token = token;
      final result = await dataSource.login(
        userName: 'u7',
        password: 'secret',
        rememberMe: rememberMe,
      );
      expect(result.isError, isFalse);
    }

    test('checked: API gets true; session survives a restart', () async {
      await login(true);
      expect(adapter.bodies.single['rememberMe'], isTrue);
      expect(hive.isSessionPersistent, isTrue);

      await restartApp();
      expect(hive.getUserModel()?.userId, 7);
      expect(hive.getJwtToken(), 'jwt-1');
      expect(hive.getUserId(), 7);
    });

    test('unchecked: API gets false; session in memory only, gone after '
        'restart', () async {
      await login(false);
      expect(adapter.bodies.single['rememberMe'], isFalse);

      expect(hive.isSessionPersistent, isFalse);
      expect(hive.getUserModel()?.userId, 7);
      expect(hive.getJwtToken(), 'jwt-1');
      expect(hive.getSellerName(), 'u7');

      await restartApp();
      expect(hive.getUserModel(), isNull, reason: 'Splash → Login');
      expect(hive.getJwtToken(), isNull);
      expect(hive.getUserId(), isNull);
      expect(hive.getLoggedInUser(), isNull);
    });

    test(
      'unchecked after a remembered session removes the old one from disk',
      () async {
        await login(true, token: 'old');
        await login(false, token: 'new');
        expect(hive.getJwtToken(), 'new');
        await restartApp();
        expect(hive.getUserModel(), isNull);
        expect(hive.getJwtToken(), isNull);
      },
    );

    test('checked after an unchecked session persists again', () async {
      await login(false, token: 'a');
      await login(true, token: 'b');
      expect(adapter.bodies.map((b) => b['rememberMe']), [false, true]);
      await restartApp();
      expect(hive.getJwtToken(), 'b');
    });

    test('logout / 401 (clearSession) clears a memory-only session', () async {
      await login(false);
      await hive.clearSession();
      expect(hive.getUserModel(), isNull);
      expect(hive.getJwtToken(), isNull);
    });

    test(
      'logout / 401 still clears a remembered session (on disk too)',
      () async {
        await login(true);
        await hive.clearSession();
        await restartApp();
        expect(hive.getUserModel(), isNull);
        expect(hive.getJwtToken(), isNull);
      },
    );

    test('device activation is untouched by the session mode', () async {
      await hive.saveActivationCode('ABCD-EFGH-IJKL-MNOP');
      await login(false);
      await restartApp();
      expect(hive.getActivationCode(), 'ABCD-EFGH-IJKL-MNOP');
    });
  });

  group('Login screen', () {
    Future<_RecordingLoginDataSource> pumpLogin(
      WidgetTester tester,
      Locale locale,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ds = _RecordingLoginDataSource();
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
                home: BlocProvider(
                  create: (_) => LoginBloc(loginDataSource: ds),
                  child: const LoginScreen(),
                ),
              ),
            ),
          ),
        );
      });
      await pumpUntilReady(
        tester,
        () => find.byType(LoginScreen).evaluate().isNotEmpty,
      );
      await tester.pumpAndSettle();
      return ds;
    }

    bool checked(WidgetTester tester) =>
        tester.widget<Checkbox>(find.byType(Checkbox)).value!;

    Future<void> fillAndSubmit(WidgetTester tester) async {
      await tester.enterText(find.byType(TextFormField).at(0), 'u7');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
    }

    for (final lang in ['ar', 'en']) {
      testWidgets('[$lang] unchecked by default → sends false', (tester) async {
        final ds = await pumpLogin(tester, Locale(lang));
        expect(checked(tester), isFalse);
        await fillAndSubmit(tester);
        expect(ds.rememberMeValues, [false]);
      });

      testWidgets('[$lang] checked → sends true', (tester) async {
        final ds = await pumpLogin(tester, Locale(lang));
        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        expect(checked(tester), isTrue);
        await fillAndSubmit(tester);
        expect(ds.rememberMeValues, [true]);
      });

      testWidgets('[$lang] Forgot Password is gone', (tester) async {
        await pumpLogin(tester, Locale(lang));
        expect(find.text('نسيت كلمة المرور؟'), findsNothing);
        expect(find.text('Forgot password?'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('label tap toggles too; RTL puts it on the right', (
      tester,
    ) async {
      await pumpLogin(tester, const Locale('ar'));
      await tester.tap(find.text('تذكرني'));
      await tester.pump();
      expect(checked(tester), isTrue);
      final card = tester.getRect(find.byType(Form));
      expect(
        tester.getCenter(find.byType(Checkbox)).dx > card.center.dx,
        isTrue,
      );
    });

    testWidgets('toggle on → off sends the latest value (false)', (
      tester,
    ) async {
      final ds = await pumpLogin(tester, const Locale('en'));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await fillAndSubmit(tester);
      expect(ds.rememberMeValues, [false]);
    });

    testWidgets('toggle off → on → off → on sends true; each submit uses the '
        'current value', (tester) async {
      final ds = await pumpLogin(tester, const Locale('en'));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byType(Checkbox));
        await tester.pump();
      }
      await fillAndSubmit(tester);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(ds.rememberMeValues, [true, false]);
    });
  });
}
