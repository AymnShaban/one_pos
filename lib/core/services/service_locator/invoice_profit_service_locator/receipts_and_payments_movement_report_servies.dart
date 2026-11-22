import '../../../../feature/main/main_reports/receipts_and_payments_movement_report/receipts_and_payments_movement_report_import.dart';

class ReceiptsAndPaymentsMovementServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerFactory<VouchersBloc>(
      () => VouchersBloc(dataSource: getIt<MainReportsDataSource>()),
    );
    getIt.registerFactory<ReceivedFromBloc>(
      () => ReceivedFromBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<DeliveredToBloc>(
      () => DeliveredToBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
    getIt.registerFactory<ReportSourceBloc>(
      () => ReportSourceBloc(dataSource: getIt<ReportsLookupDataSource>()),
    );
  }
}
