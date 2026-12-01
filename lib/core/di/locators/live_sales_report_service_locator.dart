part of '../services_imports.dart';

class LiveSalesReportServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<LiveSalesReportBloc>(
      () => LiveSalesReportBloc(dataSource: getIt<MainReportsDataSource>()),
    );
    getIt.registerFactory<DelegateBloc>(
      () => DelegateBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
  }
}
