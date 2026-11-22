import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:easy_localization/easy_localization.dart';
import 'package:upgrader/upgrader.dart';

import '../../../core/helper/helper.dart';
import '../../core/services/service_locator/services_imports.dart';
import '../auth/bloc/activation_bloc/activation_bloc.dart';
import '../auth/bloc/activation_bloc/activation_event.dart';
import '../auth/presentation/screens/activation_screen.dart';
import '../auth/presentation/screens/login_screen.dart';
import '../main/home/home_imports.dart';
import '../main/home/manager/today_bills_bloc/daily_operation_bloc.dart';

Route _activationRoute() => MaterialPageRoute(
  builder: (_) => BlocProvider(
    create: (_) => getIt<ActivationBloc>(),
    child: const ActivationScreen(),
  ),
);

Route _loginRoute() => LoginScreen.route();

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Wait for splash animation
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final hive = getIt<HiveServiceImpl>();
    final config = hive.getActivationCode();
    final appCfg = hive.getAppConfig();
    final cachedUser = getIt<IUserCache>().getUserModel();

    _debugLog(
      '[Splash] activationCode=$config | hasAppConfig=${appCfg != null} | userId=${cachedUser?.userId}',
    );

    //── Case 1: Never activated → open the activation screen directly ───────
    if (config == null && appCfg == null) {
      // Navigator.pushReplacement(context, _activationRoute());
      Navigator.pushReplacement(context, _loginRoute());
      return;
    }

    // ── Case 2: Activated but not logged in ──────────────────────────────────
    if (cachedUser == null) {
      Navigator.pushReplacement(context, _loginRoute());
      return;
    }

    // ── Case 3: Activated + logged in → check device still active ───────────
    final activationBloc = getIt<ActivationBloc>();
    String? deviceCheckError;
    try {
      await activationBloc.initDevice(context);
      activationBloc.add(const CheckDeviceActivation());

      // Wait for the first terminal (success/failure) state — ignore loading.
      // SEC-014/SEC-021: bounded wait; a hung check falls through to the app
      // with the cached session (same policy as any other non-deactivation
      // failure) instead of leaving the user on the splash forever.
      final result = await activationBloc.stream
          .firstWhere(
            (s) => s.status == Status.success || s.status == Status.failure,
          )
          .timeout(const Duration(seconds: 45));
      deviceCheckError = result.errorMessage;
    } catch (e) {
      _debugLog('[Splash] device check did not complete: $e');
    } finally {
      // The bloc is a factory instance owned by this method (SEC-021).
      await activationBloc.close();
    }
    if (!mounted) return;

    // Only force re-activation when the server explicitly tells us the device
    // was deactivated. Any other failure (network, 403, etc.) shouldn't lock
    // the user out — fall through to the main screen with cached credentials.
    if (deviceCheckError == 'device_deactivated') {
      Navigator.pushReplacement(context, _activationRoute());
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              // No ..add(InitHome()) here — HomeTab's initState fires it
              // when (and only when) the user opens the Home tab.
              create: (_) => getIt<HomeBloc>(),
            ),
            BlocProvider(create: (_) => getIt<DailyOperationsBloc>()),
            BlocProvider<TopSellingBloc>(
              create: (_) => getIt<TopSellingBloc>(),
            ),

            BlocProvider<LowStockBloc>(create: (_) => getIt<LowStockBloc>()),
            BlocProvider(create: (_) => getIt<NavBloc>()),
          ],
          child: UpgradeAlert(
            showIgnore: false,
            showLater: false,

            barrierDismissible: false,
            upgrader: Upgrader(
              debugDisplayAlways: false,
              debugLogging: kDebugMode, // SEC-017 / BUILD-008
              languageCode: 'ar',
              countryCode: 'EG',
              messages: UpgraderMessages(code: context.locale.languageCode),
            ),
            child: const MainScreen(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white4,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(seconds: 2),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.scale(scale: value, child: child),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(AppAssets.appLogo, height: 250),
          ),
        ),
      ),
    );
  }
}

/// SEC-004: activation/config diagnostics only in debug builds (debugPrint
/// is not stripped from release builds and would leak codes/config to logcat).
void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
