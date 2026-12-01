import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upgrader/upgrader.dart';

import '../../../../core/di/services_imports.dart';
import '../../../auth/presentation/manager/activation_bloc/activation_bloc.dart';
import '../../../auth/presentation/screens/activation_screen.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../home/home_imports.dart';
import '../../../home/presentation/manager/today_bills_bloc/daily_operation_bloc.dart';
import '../manager/splash_destination_resolver.dart';

Route<dynamic> splashRouteFor(
  BuildContext context,
  SplashDestination destination,
) => switch (destination) {
  SplashDestination.login => LoginScreen.route(),
  SplashDestination.activation => MaterialPageRoute(
    builder: (_) => BlocProvider(
      create: (context) => getIt<ActivationBloc>()..initDevice(context),
      child: const ActivationScreen(),
    ),
  ),
  SplashDestination.home => _homeRoute(context.locale.languageCode),
};

Route<dynamic> _homeRoute(String languageCode) => MaterialPageRoute(
  builder: (_) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<HomeBloc>()),
      BlocProvider(create: (_) => getIt<DailyOperationsBloc>()),
      BlocProvider<TopSellingBloc>(create: (_) => getIt<TopSellingBloc>()),
      BlocProvider<LowStockBloc>(create: (_) => getIt<LowStockBloc>()),
      BlocProvider(create: (_) => getIt<NavBloc>()),
    ],
    child: UpgradeAlert(
      showIgnore: false,
      showLater: false,
      barrierDismissible: false,
      upgrader: Upgrader(
        debugDisplayAlways: false,
        debugLogging: kDebugMode,
        languageCode: 'ar',
        messages: UpgraderMessages(code: languageCode),
      ),
      child: const MainScreen(),
    ),
  ),
);
