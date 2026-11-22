import '../../../../feature/main/main_reports/expense_analysis/expense_analysis_imports.dart';

class ExpenseAnalysisServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<ExpenseAccountsBloc>(
      () => ExpenseAccountsBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<ExpenseReportBloc>(
      () => ExpenseReportBloc(dataSource: getIt<MainReportsDataSource>()),
    );
  }
}
