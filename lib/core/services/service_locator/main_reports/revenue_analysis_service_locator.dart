import '../../../../feature/main/main_reports/revenue_analysis/revenue_analysis_import.dart';

class RevenueAnalysisServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<RevenueAccountsBloc>(
      () => RevenueAccountsBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<RevenueReportBloc>(
      () => RevenueReportBloc(dataSource: getIt<MainReportsDataSource>()),
    );
  }
}
