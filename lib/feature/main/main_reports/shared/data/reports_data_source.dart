import '../../../../../core/constant/end_points.dart';
import '../../../../../core/datasource/generic_data_source.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../branch_profit_report/data/models/branch_profit_request_model.dart';
import '../../branch_profit_report/data/models/branch_profit_response_model.dart';
import '../../expense_analysis/data/models/expense_report_request_model.dart';
import '../../expense_analysis/data/models/expense_report_response_model.dart';
import '../../invoices_profit/data/models/invoice_profit_request_model.dart';
import '../../invoices_profit/data/models/invoice_profit_response_model.dart';
import '../../item_movement_balance/data/models/item_movement_balance_request_model.dart';
import '../../item_movement_balance/data/models/item_movement_balance_response_model.dart';
import '../../item_profit_report/data/models/item_profit_request_model.dart';
import '../../item_profit_report/data/models/item_profit_response_model.dart';
import '../../items_movement/data/models/item_movement_request_model.dart';
import '../../items_movement/data/models/item_movement_response_model.dart';
import '../../live_sales_report/live_sales_report_imports.dart'
    show SalesMovementsReportRequest, SalesMovementsReportResponse;
import '../../receipts_and_payments_movement_report/data/models/et_movement_report_response_model.dart';
import '../../receipts_and_payments_movement_report/data/models/et_movement_request_model.dart';
import '../../revenue_analysis/data/models/revenue_report_request_model.dart';
import '../../revenue_analysis/data/models/revenue_report_response_model.dart';

class MainReportsDataSource {
  MainReportsDataSource({required GenericDataSource genericDataSource})
      : _generic = genericDataSource;

  final GenericDataSource _generic;

  Future<Either<Failure, BranchProfitResponseModel>> getBranchProfitReport(
    BranchProfitRequestModel request,
  ) =>
      _post(EndPoints.branchProfitReport, request.toJson(),
          BranchProfitResponseModel.fromJson);

  Future<Either<Failure, ExpenseReportResponseModel>> getExpenseReport(
    ExpenseReportRequestModel request,
  ) =>
      _post(EndPoints.expenseReportDetails, request.toJson(),
          ExpenseReportResponseModel.fromJson);

  Future<Either<Failure, RevenueReportResponseModel>> getRevenueReport(
    RevenueReportRequestModel request,
  ) =>
      _post(EndPoints.revenueReport, request.toJson(),
          RevenueReportResponseModel.fromJson);

  Future<Either<Failure, InvoiceProfitResponseModel>> getInvoiceProfitReport(
    BillRevenueRequestModel request,
  ) =>
      _post(EndPoints.getInvoiceProfitReport, request.toJson(),
          InvoiceProfitResponseModel.fromJson);

  Future<Either<Failure, ItemProfitResponseModel>> getItemProfitReport(
    ItemProfitRequestModel request,
  ) =>
      _post(EndPoints.materialProfitReport, request.toJson(),
          ItemProfitResponseModel.fromJson);

  Future<Either<Failure, ItemMovementBalanceResponseModel>>
      getItemMovementBalanceReport(ItemMovementBalanceRequestModel request) =>
          _post(EndPoints.itemMovementBalanceReport, request.toJson(),
              ItemMovementBalanceResponseModel.fromJson);

  Future<Either<Failure, EtMovementReportResponseModel>> getVouchersReport(
    EtMovementReportRequestModel request,
  ) =>
      _post(EndPoints.getVouchersReport, request.toJson(),
          EtMovementReportResponseModel.fromJson);

  Future<Either<Failure, SalesMovementsReportResponse>> getLiveSalesReport(
    SalesMovementsReportRequest request,
  ) =>
      _post(EndPoints.salesMovementsReport, request.toJson(),
          SalesMovementsReportResponse.fromJson);

  Future<Either<Failure, ItemMovementResponseModel>> getItemMovementReport(
    ItemMovementRequestModel request,
  ) {
    return _generic.postData<ItemMovementResponseModel>(
      endpoint: EndPoints.itemMovementReport,
      data: request.toJson(),
      fromJsonListOrMap: (list, map) => map != null
          ? ItemMovementResponseModel.fromJson(map)
          : const ItemMovementResponseModel(success: false, items: []),
    );
  }

  Future<Either<Failure, T>> _post<T>(
    String endpoint,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return _generic.postData<T>(
      endpoint: endpoint,
      data: body,
      fromJson: fromJson,
    );
  }
}
