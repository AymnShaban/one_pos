import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/localization/app_languages.dart';
import 'package:one_pos/core/permissions/permission_service.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/core/theme/light_theme.dart';
import 'package:one_pos/core/widgets/language/custom_language.dart'
    show NavigationService;
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TestUser { fullAccess, restricted, restrictedNoPrices }

UserModel testUserModel(TestUser user) => UserModel(
  userId: 1,
  userName: 'u',
  fullUserName: 'Test User',
  token: 't',
  fullAccess: user == TestUser.fullAccess,
  showPrice: user != TestUser.restrictedNoPrices,
);

const Map<String, Size> testViewports = {
  'phone-small 320x568': Size(320, 568),
  'phone 360x800': Size(360, 800),
  'phone 412x915': Size(412, 915),
  'tablet-portrait 800x1280': Size(800, 1280),
  'tablet-landscape 1280x800': Size(1280, 800),
  'tablet-10 1024x768': Size(1024, 768),
  'tablet-large 1600x2560': Size(1600, 2560),
};

const MethodChannel _permissionsChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

class PermissionChannelStub {
  PermissionChannelStub(this.status);

  int status;
  int openSettingsCalls = 0;
  int requestCalls = 0;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissionsChannel, (call) async {
          switch (call.method) {
            case 'requestPermissions':
              requestCalls++;
              final requested = (call.arguments as List).cast<int>();
              return {for (final p in requested) p: status};
            case 'checkPermissionStatus':
              return status;
            case 'openAppSettings':
              openSettingsCalls++;
              return true;
          }
          return null;
        });
  }

  static void uninstall() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .setMockMethodCallHandler(_permissionsChannel, null);
}

bool _localizationReady = false;

Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(412, 915),
  double textScale = 1.0,
  TestUser user = TestUser.fullAccess,
  double devicePixelRatio = 2.0,
  EdgeInsets? keyboard,
  List<NavigatorObserver> navigatorObservers = const [],
  void Function(GetIt getIt)? registerDependencies,
}) async {
  if (!_localizationReady) {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    _localizationReady = true;
  }
  tester.view
    ..devicePixelRatio = devicePixelRatio
    ..physicalSize = size * devicePixelRatio;
  if (keyboard != null) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboard.bottom * devicePixelRatio,
    );
  }
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  final getIt = GetIt.instance;
  if (getIt.isRegistered<PermissionService>()) {
    getIt.unregister<PermissionService>();
  }
  getIt.registerSingleton<PermissionService>(
    PermissionService(userReader: () => testUserModel(user)),
  );
  registerDependencies?.call(getIt);

  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLanguages.supported,
        path: 'assets/translation',
        fallbackLocale: const Locale('ar'),
        useFallbackTranslations: true,
        startLocale: locale,
        saveLocale: false,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          fontSizeResolver: AppFontScale.resolveSp,
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            builder: (context, child) => AppTextScaleScope(child: child!),
            theme: AppThemeData.light(context),
            navigatorKey: NavigationService.navigatorKey,
            scaffoldMessengerKey: NavigationService.scaffoldMessengerKey,
            navigatorObservers: navigatorObservers,
            home: home,
          ),
        ),
      ),
    );
    for (var i = 0; i < 100; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
      if (find.byWidget(home).evaluate().isNotEmpty) break;
    }
  });
  await tester.pump();
}

List<String> takeLayoutErrors(WidgetTester tester) {
  final errors = <String>[];
  Object? e;
  while ((e = tester.takeException()) != null) {
    errors.add(e.toString().split('\n').first);
  }
  return errors;
}

bool isFullyVisible(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder.first);
  final view = tester.view;
  final logical = view.physicalSize / view.devicePixelRatio;
  final keyboardTop =
      logical.height - view.viewInsets.bottom / view.devicePixelRatio;
  return rect.left >= -0.5 &&
      rect.top >= -0.5 &&
      rect.right <= logical.width + 0.5 &&
      rect.bottom <= keyboardTop + 0.5;
}

/// TEST-009: waits for real async work (translation assets, preferences,
/// platform channels) until [ready] holds, instead of sleeping a guessed
/// duration. Fails with [reason] if the condition is never reached.
Future<void> pumpUntilReady(
  WidgetTester tester,
  bool Function() ready, {
  String reason = 'expected UI state was never reached',
}) async {
  // Only the wait runs in the real zone; frames are pumped in the test's fake
  // zone so widgets (and lazily created blocs) are built there and keep
  // reacting to `pump`/`pumpAndSettle` afterwards.
  for (var i = 0; i < 500 && !ready(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(ready(), isTrue, reason: reason);
}

/// The locale currently applied to the app's first [Scaffold].
Locale currentLocale(WidgetTester tester) =>
    Localizations.localeOf(tester.element(find.byType(Scaffold).first));
