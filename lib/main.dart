import 'dart:developer' as developer;

import 'package:device_preview/device_preview.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:one_pos/feature/splash/splash_screen.dart';
import 'core/local/hive_service_impl.dart';
import 'core/permissions/permissions.dart';
import 'core/localization/locale_rebuild_scope.dart';
import 'core/theme/app_font_scale.dart';
import 'core/services/bloc_observer.dart';
import 'core/services/service_locator/services_imports.dart';
import 'core/theme/light_theme.dart';
import 'core/widgets/custom_language.dart';
import 'feature/auth/bloc/log_in_bloc/log_in_bloc.dart';
import 'feature/main/home/home_imports.dart';
import 'feature/main/home/manager/today_bills_bloc/daily_operation_bloc.dart';
import 'core/firebase/firebase_bootstrap.dart';

// ...
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installGlobalErrorHandlers();
  await setup();
  await EasyLocalization.ensureInitialized();
  // The observer prints every state change; keep it out of release builds
  // (SEC-017).
  if (kDebugMode) Bloc.observer = MyBlocObserver();
  await HiveServiceImpl.init();
  // Receipt Designer persistence (own Hive box) — after Hive.initFlutter above.
  await ReceiptDesignerServiceLocator.openBox();
  // SEC-007: the snapshot built inside setup() ran before Hive was open (so it
  // was always "guest"). Rebuild it now that the cached user is readable.
  getIt<PermissionService>().refresh();

  // Crash-proof: Firebase + App Check on supported platforms only; the POS
  // keeps working without it (only the AI assistant is hidden).
  await FirebaseBootstrap.init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translation',
      // No startLocale: on first launch the device language is used when it
      // is supported (ar/en/fr), otherwise Arabic. A language picked in
      // Settings is saved by EasyLocalization and restored on next start.
      fallbackLocale: const Locale('ar'),
      // UI-001: a key missing in the current language (fr is incomplete)
      // shows the fallback translation instead of the raw key.
      useFallbackTranslations: true,
      child: DevicePreview(
        // BUILD-007: same flag as appBuilder below (was !kReleaseMode, which
        // also enabled the preview frame in profile builds).
        enabled: kDebugMode,
        builder: (context) => const MyApp(),
      ),
    ),
  );
}

/// INIT-001: last-resort handlers so framework and uncaught async errors are
/// recorded instead of disappearing. They only log (debug console in debug,
/// `dart:developer` log otherwise); a crash-reporting service (e.g.
/// Crashlytics) needs a new dependency and a project-owner decision.
void _installGlobalErrorHandlers() {
  final previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    developer.log(
      'FlutterError: ${details.exceptionAsString()}',
      name: 'one_pos',
      error: details.exception,
      stackTrace: details.stack,
    );
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    developer.log(
      'Uncaught async error',
      name: 'one_pos',
      error: error,
      stackTrace: stack,
    );
    return true; // handled: logged, the app keeps running
  };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      // Every .sp goes through one device-class scale (phone/tablet/large)
      // instead of growing linearly with the screen.
      fontSizeResolver: AppFontScale.resolveSp,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          // Always the EasyLocalization locale. (In debug this used to come from
          // DevicePreview, so switching language in Settings changed the
          // strings but not MaterialApp's locale / text direction.)
          locale: context.locale,

          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,

          // Clamp the system text scale, inside DevicePreview's simulated
          // MediaQuery when it is enabled.
          builder: (context, child) {
            final scaled = AppTextScaleScope(
              // Refresh every screen (incl. const subtrees and pages lower in
              // the stack) when the language changes.
              child: LocaleRebuildScope(child: child!),
            );
            return kDebugMode
                ? DevicePreview.appBuilder(context, scaled)
                : scaled;
          },

          theme: AppThemeData.light(context),

          navigatorKey: NavigationService.navigatorKey,
          scaffoldMessengerKey: NavigationService.scaffoldMessengerKey,

          home: BlocProvider(
            create: (_) => getIt<LoginBloc>(),
            child: MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => getIt<HomeBloc>()),
                BlocProvider(create: (_) => getIt<DailyOperationsBloc>()),
                BlocProvider<TopSellingBloc>(
                  create: (_) => getIt<TopSellingBloc>(),
                ),
                BlocProvider<LowStockBloc>(
                  create: (_) => getIt<LowStockBloc>(),
                ),
                BlocProvider(create: (_) => getIt<NavBloc>()),
              ],
              child: const SplashScreen(),
            ),
          ),
        );
      },
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
