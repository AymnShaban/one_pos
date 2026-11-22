import '../../../../feature/main/main_reports/item_movement_balance/item_movement_balance_import.dart';

class ItemMovementBalanceServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<ItemMovementBalanceBloc>(
      () => ItemMovementBalanceBloc(dataSource: getIt<MainReportsDataSource>()),
    );
    getIt.registerFactory<MaterialGroupMotionReportSourceBloc>(
      () => MaterialGroupMotionReportSourceBloc(
        dataSource: getIt<ReportsLookupDataSource>(),
      ),
    );
  }
}
