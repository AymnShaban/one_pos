import '../../cache/lookup_cache.dart';

import '../../../features/customer_account_statement/customer_account_imports.dart';

class CustomerAccountStatementServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<MainAccountsDataSource>(
      () => MainAccountsDataSourceImpl(
        genericDataSource: getIt<GenericDataSource>(),
      ),
    );

    getIt.registerLazySingleton<CustomerSupplierDataSource>(
      () => CustomerSupplierDataSourceImpl(
        genericDataSource: getIt<GenericDataSource>(),
      ),
    );
    getIt.registerLazySingleton<CustomerStatementDataSource>(
      () => CustomerStatementDataSourceImpl(
        genericDataSource: getIt<GenericDataSource>(),
      ),
    );
    getIt.registerLazySingleton<CustomerAccountReportSourceDataSource>(
      () => CustomerAccountReportSourceDataSourceImpl(
        genericDataSource: getIt<GenericDataSource>(),
        cache: getIt<LookupCache>(),
      ),
    );

    getIt.registerFactory<MainAccountsBloc>(
      () => MainAccountsBloc(dataSource: getIt<MainAccountsDataSource>()),
    );

    getIt.registerFactory<CustomerSupplierBloc>(
      () =>
          CustomerSupplierBloc(dataSource: getIt<CustomerSupplierDataSource>()),
    );
    getIt.registerFactory<CustomerStatementReportBloc>(
      () => CustomerStatementReportBloc(
        dataSource: getIt<CustomerStatementDataSource>(),
      ),
    );
    getIt.registerFactory<CustomerAccountReportSourceBloc>(
      () => CustomerAccountReportSourceBloc(
        dataSource: getIt<CustomerAccountReportSourceDataSource>(),
      ),
    );
  }
}
