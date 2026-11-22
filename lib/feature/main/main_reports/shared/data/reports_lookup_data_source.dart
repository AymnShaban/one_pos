import '../../../../../core/cache/lookup_cache.dart';
import '../../../../../core/constant/end_points.dart';
import '../../../../../core/datasource/generic_data_source.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../expense_analysis/data/models/expense_account_model.dart';
import '../../invoices_profit/data/models/bill_source_model.dart';
import '../../invoices_profit/data/models/customer_model.dart';
import '../../invoices_profit/data/models/employee_model.dart';
import '../../invoices_profit/data/models/parent_account_model.dart';
import '../../invoices_profit/data/models/pay_way_model.dart';
import '../../invoices_profit/data/models/user_model.dart';
import '../../items_movement/data/models/mti_report_source_model.dart';
import '../../live_sales_report/live_sales_report_imports.dart' show DelegateModel;
import '../../receipts_and_payments_movement_report/data/models/delivered_to_model.dart';
import '../../receipts_and_payments_movement_report/data/models/received_from_model.dart';
import '../../revenue_analysis/data/models/revenue_account_model.dart';
import '../branches/data/models/branch_model.dart';
import '../cost_centers/data/models/cost_center_model.dart';
import '../currencies/data/models/currency_model.dart';
import '../group/data/models/group_model.dart';
import '../products/data/models/product_model.dart';
import '../report_sources/data/models/report_source_model.dart';
import '../store/data/models/store_model.dart';

class ReportsLookupDataSource {
  ReportsLookupDataSource({
    required GenericDataSource genericDataSource,
    required LookupCache cache,
  })  : _generic = genericDataSource,
        _cache = cache;

  final GenericDataSource _generic;
  final LookupCache _cache;

  Future<Either<Failure, List<BranchModel>>> getBranches({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitCompanyBranches, BranchModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<CurrencyModel>>> getCurrencies({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getCurrencies, CurrencyModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<CostCenterModel>>> getCostCenters({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitCostCenters, CostCenterModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<EmployeeModel>>> getEmployees({
    String? searchText,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitEmployees, EmployeeModel.fromJson,
          query: _search('searchText', searchText), forceRefresh: forceRefresh);

  Future<Either<Failure, List<CustomerModel>>> getCustomers({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitCustomers, CustomerModel.fromJson,
          query: _search('search', search), forceRefresh: forceRefresh);

  Future<Either<Failure, List<UserModel>>> getUsers({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitUsers, UserModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<PayWayModel>>> getPayWays({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getPayWays, PayWayModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<BillSourceModel>>> getBillSources({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitSources, BillSourceModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<ParentAccountModel>>> getParentAccounts({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getInvoiceProfitParentAccounts,
          ParentAccountModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<StoreModel>>> getStores({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getStores, StoreModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<GroupModel>>> getGroups({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getGroups, GroupModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<ProductModel>>> getProducts({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getAllItems, ProductModel.fromJson,
          query: _search('search', search), forceRefresh: forceRefresh);

  Future<Either<Failure, List<ReportSourceModel>>> getReportSources({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getReportSources, ReportSourceModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<ReportSourceModel>>>
      getMaterialGroupMotionReportSources({bool forceRefresh = false}) =>
          _list(EndPoints.getMaterialGroupMotionReportSources,
              ReportSourceModel.fromJson,
              forceRefresh: forceRefresh);

  Future<Either<Failure, List<MTIReportSourceModel>>> getMtiReportSources({
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getReportSourcesMti, MTIReportSourceModel.fromJson,
          forceRefresh: forceRefresh);

  Future<Either<Failure, List<DelegateModel>>> getDelegates({
    String search = '',
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getDelegates, DelegateModel.fromJson,
          query: {'search': search}, forceRefresh: forceRefresh);

  Future<Either<Failure, List<DeliveredToModel>>> getDeliveredTo({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getDeliveredTo, DeliveredToModel.fromJson,
          query: _search('search', search), forceRefresh: forceRefresh);

  Future<Either<Failure, List<ReceivedFromModel>>> getReceivedFrom({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.getReceivedFrom, ReceivedFromModel.fromJson,
          query: _search('search', search), forceRefresh: forceRefresh);

  Future<Either<Failure, List<ExpenseAccountModel>>> getExpenseAccounts({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.expenseAccounts, ExpenseAccountModel.fromJson,
          query: _search('search', search), forceRefresh: forceRefresh);

  Future<Either<Failure, List<RevenueAccountModel>>> getRevenueAccounts({
    String? search,
    bool forceRefresh = false,
  }) =>
      _list(EndPoints.revenueAccounts, RevenueAccountModel.fromJson,
          query: _search('Search', search), forceRefresh: forceRefresh);

  void clearCache() => _cache.clear();

  Map<String, dynamic> _search(String key, String? value) =>
      value != null && value.isNotEmpty ? {key: value} : const {};

  Future<Either<Failure, List<T>>> _list<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic> query = const {},
    bool forceRefresh = false,
  }) async {
    Future<Either<Failure, List<T>>> request() => _generic.fetchData<T>(
          endpoint: endpoint,
          queryParameters: query.isEmpty ? null : query,
          fromJson: fromJson,
        );

    final isSearch = query.values.any((v) => v != null && v != '');
    if (isSearch) return request();

    final result = await _cache.resolve<List<T>>(
      endpoint,
      request,
      forceRefresh: forceRefresh,
    );
    return result.fold((l) => Left(l), (r) => Right(List<T>.of(r)));
  }
}
