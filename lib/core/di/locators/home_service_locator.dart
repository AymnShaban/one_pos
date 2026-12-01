part of '../services_imports.dart';

class HomeServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<DashboardDataSource>(
      () => DashboardDataSourceImpl(getIt<GenericDataSource>()),
    );
    getIt.registerFactory<HomeBloc>(
      () => HomeBloc(dashboard: getIt<DashboardDataSource>()),
    );

    getIt.registerLazySingleton<DailyOperationDataSource>(
      () => DailyOperationDataSourceImpl(getIt<GenericDataSource>()),
    );
    getIt.registerFactory<DailyOperationsBloc>(
      () => DailyOperationsBloc(dataSource: getIt<DailyOperationDataSource>()),
    );

    getIt.registerLazySingleton<TopSellingDataSource>(
      () => TopSellingDataSourceImpl(getIt<GenericDataSource>()),
    );
    getIt.registerFactory<TopSellingBloc>(
      () => TopSellingBloc(dataSource: getIt<TopSellingDataSource>()),
    );

    getIt.registerLazySingleton<LowStockDataSource>(
      () => LowStockDataSourceImpl(getIt<GenericDataSource>()),
    );
    getIt.registerFactory<LowStockBloc>(
      () => LowStockBloc(dataSource: getIt<LowStockDataSource>()),
    );

    getIt.registerFactory<NavBloc>(() => NavBloc());
  }
}
