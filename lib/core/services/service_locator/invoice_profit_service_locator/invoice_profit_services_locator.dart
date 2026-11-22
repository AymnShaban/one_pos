import '../../../../feature/main/main_reports/invoices_profit/invoice_profit_imports.dart';

class InvoiceProfitServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<ParentAccountsBloc>(
      () => ParentAccountsBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<CustomersBloc>(
      () => CustomersBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<EmployeesBloc>(
      () => EmployeesBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<CostCentersBloc>(
      () => CostCentersBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<CurrenciesBloc>(
      () => CurrenciesBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<UsersBloc>(
      () => UsersBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<BranchesBloc>(
      () => BranchesBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<PayWaysBloc>(
      () => PayWaysBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<BillSourcesBloc>(
      () => BillSourcesBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<InvoiceProfitBloc>(
      () => InvoiceProfitBloc(dataSource: getIt<MainReportsDataSource>()),
    );
  }
}
