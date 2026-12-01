import 'package:device_preview/device_preview.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:one_pos/features/splash/presentation/screens/splash_screen.dart';
import 'core/storage/hive/hive_service_impl.dart';
import 'core/storage/secure/secure_storage.dart';
import 'core/permissions/permissions.dart';
import 'core/keyboard/app_keyboard_scope.dart';
import 'core/localization/app_languages.dart';
import 'core/localization/locale_rebuild_scope.dart';
import 'core/theme/app_font_scale.dart';
import 'core/theme/app_system_ui.dart';
import 'core/bloc/bloc_observer.dart';
import 'core/di/services_imports.dart';
import 'core/theme/light_theme.dart';
import 'core/widgets/language/custom_language.dart';
import 'features/auth/presentation/manager/log_in_bloc/log_in_bloc.dart';
import 'features/home/home_imports.dart';
import 'features/home/presentation/manager/today_bills_bloc/daily_operation_bloc.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/errors/error_reporting.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorReporting.install(reporters: const [LogCrashReporter()]);
  await setup();
  if (kDebugMode) Bloc.observer = MyBlocObserver();
  await Future.wait<void>([
    EasyLocalization.ensureInitialized(),
    FirebaseBootstrap.init(),
    _openLocalStorage(),
  ]);
  SystemChrome.setSystemUIOverlayStyle(AppSystemUi.appDefault);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    EasyLocalization(
      supportedLocales: AppLanguages.supported,
      path: 'assets/translation',
      fallbackLocale: const Locale('ar'),
      useFallbackTranslations: true,
      child: DevicePreview(
        enabled: kDebugMode,
        builder: (context) => const MyApp(),
      ),
    ),
  );
}

Future<void> _openLocalStorage() async {
  await HiveServiceImpl.init(secureStorage: getIt<SecureStorage>());
  await ReceiptDesignerServiceLocator.openBox();
  getIt<PermissionService>().refresh();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      fontSizeResolver: AppFontScale.resolveSp,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          locale: context.locale,

          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,

          builder: (context, child) {
            final scaled = AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppSystemUi.appDefault,
              child: AppTextScaleScope(
                child: LocaleRebuildScope(
                  child: AppKeyboardScope(child: child!),
                ),
              ),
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
