import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/utils/helper.dart' show Status;
import 'package:one_pos/features/home/data/models/daily_operation_model.dart';
import 'package:one_pos/features/home/presentation/manager/today_bills_bloc/daily_operation_bloc.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/basket/basket_imports.dart' show BasketBloc;
import 'package:one_pos/features/employee_affairs/presentation/screens/employee_affairs_screen.dart';
import 'package:one_pos/features/home/home_imports.dart';
import 'package:one_pos/features/settings/settings_imports.dart';

import '../../helpers/pump_app.dart';
import '../sales/pos_fixtures.dart';

class _Dashboard implements DashboardDataSource {
  int calls = 0;
  bool fail = false;

  @override
  Future<Either<Failure, DashboardBalancesModel>> getBalances() async {
    calls++;
    if (fail) return Left(ServerFailure(message: 'down'));
    return Right(DashboardBalancesModel.fromJson(const {}));
  }
}

class _Daily implements DailyOperationDataSource {
  int calls = 0;

  @override
  Future<Either<Failure, List<DailyOperationModel>>>
  getDailyOperations() async {
    calls++;
    return const Right([]);
  }
}

class _TopSelling implements TopSellingDataSource {
  int calls = 0;

  @override
  Future<Either<Failure, List<TopSellingItemModel>>> getTopSellingItems({
    int top = 5,
    String sortBy = 'qty',
  }) async {
    calls++;
    return const Right([]);
  }
}

class _LowStock implements LowStockDataSource {
  int calls = 0;

  @override
  Future<Either<Failure, List<LowStockItemModel>>> getLowStockItems({
    int top = 5,
  }) async {
    calls++;
    return const Right([]);
  }
}

class _Auth extends Fake implements AuthDataSource {}

class _Harness {
  final dashboard = _Dashboard();
  final daily = _Daily();
  final topSelling = _TopSelling();
  final lowStock = _LowStock();
  final nav = NavBloc();
  late final top = TopSellingBloc(dataSource: topSelling);
  late final low = LowStockBloc(dataSource: lowStock);
  int basketBlocs = 0;

  void register(GetIt getIt) {
    getIt.registerLazySingleton<BasketBloc>(() {
      basketBlocs++;
      return testBasketBloc();
    });
    _registerSettings(getIt);
  }

  Widget get screen => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => HomeBloc(dashboard: dashboard)),
      BlocProvider(create: (_) => DailyOperationsBloc(dataSource: daily)),
      BlocProvider.value(value: top),
      BlocProvider.value(value: low),
      BlocProvider.value(value: nav),
    ],
    child: const MainScreen(),
  );

  Future<void> close() async {
    await nav.close();
    await top.close();
    await low.close();
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _registerSettings(GetIt getIt) {
  getIt.registerFactory<SettingsBloc>(
    () => SettingsBloc(
      hiveService: HiveServiceImpl.instance,
      authDataSource: _Auth(),
    ),
  );
}

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('opens on Home and loads the home data', (tester) async {
    final h = _Harness();
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    expect(find.byType(HomeTab), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(h.nav.state.currentIndex, 0);
    expect(h.dashboard.calls, greaterThanOrEqualTo(1));
    expect(h.daily.calls, greaterThanOrEqualTo(1));
    expect(h.topSelling.calls, 1);
    expect(h.lowStock.calls, 1);
  });

  testWidgets('tabs are built lazily: unvisited tabs are not created', (
    tester,
  ) async {
    final h = _Harness();
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    expect(find.byType(SettingsTab, skipOffstage: false), findsNothing);
    expect(
      find.byType(EmployeeAffairsScreen, skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('bottom navigation switches tabs and keeps visited ones', (
    tester,
  ) async {
    final h = _Harness();
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.badge_outlined));
    await _settle(tester);
    expect(h.nav.state.currentIndex, 3);
    expect(find.byType(EmployeeAffairsScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await _settle(tester);
    expect(h.nav.state.currentIndex, 0);
    expect(find.byType(HomeTab), findsOneWidget);
    expect(
      find.byType(EmployeeAffairsScreen, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('settings tab is created with its own bloc on first visit', (
    tester,
  ) async {
    final h = _Harness();
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await _settle(tester);
    expect(h.nav.state.currentIndex, 4);
    expect(find.byType(SettingsTab), findsOneWidget);
  });

  testWidgets('already loaded top-selling and low-stock are not refetched', (
    tester,
  ) async {
    final h = _Harness();
    addTearDown(h.close);
    h.top.add(const LoadTopSellingItems());
    h.low.add(const LoadLowStockItems());
    await tester.pump();
    expect(h.top.state.status, Status.success);
    expect(h.low.state.status, Status.success);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    expect(h.topSelling.calls, 1);
    expect(h.lowStock.calls, 1);
  });

  testWidgets('a dashboard failure keeps the screen usable', (tester) async {
    final h = _Harness()..dashboard.fail = true;
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);

    expect(find.byType(HomeTab), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.badge_outlined));
    await _settle(tester);
    expect(h.nav.state.currentIndex, 3);
  });

  testWidgets('a new session resolves a fresh BasketBloc for its tabs', (
    tester,
  ) async {
    final h = _Harness();
    addTearDown(h.close);
    await pumpApp(tester, h.screen, registerDependencies: h.register);
    await _settle(tester);
    expect(h.basketBlocs, 1);

    await tester.pumpWidget(const SizedBox());
    GetIt.I.resetLazySingleton<BasketBloc>();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeBloc(dashboard: h.dashboard)),
          BlocProvider(create: (_) => DailyOperationsBloc(dataSource: h.daily)),
          BlocProvider.value(value: h.top),
          BlocProvider.value(value: h.low),
          BlocProvider.value(value: h.nav),
        ],
        child: const MaterialApp(home: MainScreen()),
      ),
    );
    await _settle(tester);
    expect(h.basketBlocs, 2);
  });
}
