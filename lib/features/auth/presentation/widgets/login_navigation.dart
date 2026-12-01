import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/services_imports.dart';
import '../../../home/home_imports.dart';
import '../../../home/presentation/manager/today_bills_bloc/daily_operation_bloc.dart';

Route<void> mainShellRoute() => MaterialPageRoute<void>(
  builder: (_) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<HomeBloc>()),
      BlocProvider(create: (_) => getIt<DailyOperationsBloc>()),
      BlocProvider<TopSellingBloc>(create: (_) => getIt<TopSellingBloc>()),
      BlocProvider<LowStockBloc>(create: (_) => getIt<LowStockBloc>()),
      BlocProvider(create: (_) => getIt<NavBloc>()),
    ],
    child: const MainScreen(),
  ),
);
