import '../../../../feature/main/main_reports/items_movement/items_movement_import.dart';

class ItemMovementServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<ItemMovementBloc>(
      () => ItemMovementBloc(dataSource: getIt<MainReportsDataSource>()),
    );
    getIt.registerFactory<GroupsBloc>(
      () => GroupsBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<ProductsBloc>(
      () => ProductsBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<StoresBloc>(
      () => StoresBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<MTIReportSourceBloc>(
      () => MTIReportSourceBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
  }
}
