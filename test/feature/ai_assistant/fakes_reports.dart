// Fake report / lookup / customer datasources for the v2 tools. Every call
// is appended to [callLog] as "Datasource.method" so tests can assert the
// right endpoint wrapper was called exactly once, and the last request
// objects are kept for argument assertions.
import 'package:one_pos/core/http/either.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/feature/main/basket/basket_imports.dart'
    show PayWaysDataSource, PayWayModel;
import 'package:one_pos/feature/main/customer_account_statement/customer_account_imports.dart'
    show
        CustomerSupplierDataSource,
        CustomerSupplierModel,
        CustomerStatementDataSource,
        CustomerAccountReportSourceDataSource,
        CustomerAccountReportSourceModel,
        CustomerAccountStatementResponseModel;
import 'package:one_pos/feature/main/customer_account_statement/data/models/report_source_request_model.dart'
    as stmt
    show CustomerStatementRequestModel;
import 'package:one_pos/feature/main/invoice_setup/invoice_setup_imports.dart'
    as setup
    show BranchDataSource, BranchModel;
import 'package:one_pos/feature/main/main_reports/branch_profit_report/data/models/branch_profit_request_model.dart';
import 'package:one_pos/feature/main/main_reports/branch_profit_report/data/models/branch_profit_response_model.dart';
import 'package:one_pos/feature/main/main_reports/expense_analysis/data/models/expense_account_model.dart';
import 'package:one_pos/feature/main/main_reports/expense_analysis/data/models/expense_report_request_model.dart';
import 'package:one_pos/feature/main/main_reports/expense_analysis/data/models/expense_report_response_model.dart';
import 'package:one_pos/feature/main/main_reports/invoices_profit/data/models/bill_source_model.dart';
import 'package:one_pos/feature/main/main_reports/invoices_profit/data/models/invoice_profit_request_model.dart';
import 'package:one_pos/feature/main/main_reports/invoices_profit/data/models/invoice_profit_response_model.dart';
import 'package:one_pos/feature/main/main_reports/item_movement_balance/data/models/item_movement_balance_request_model.dart';
import 'package:one_pos/feature/main/main_reports/item_movement_balance/data/models/item_movement_balance_response_model.dart';
import 'package:one_pos/feature/main/main_reports/item_profit_report/data/models/item_profit_request_model.dart';
import 'package:one_pos/feature/main/main_reports/item_profit_report/data/models/item_profit_response_model.dart';
import 'package:one_pos/feature/main/main_reports/items_movement/data/models/item_movement_request_model.dart';
import 'package:one_pos/feature/main/main_reports/items_movement/data/models/item_movement_response_model.dart';
import 'package:one_pos/feature/main/main_reports/live_sales_report/live_sales_report_imports.dart'
    show
        SalesMovementsReportRequest,
        SalesMovementsReportResponse,
        DelegateModel;
import 'package:one_pos/feature/main/main_reports/receipts_and_payments_movement_report/data/models/et_movement_report_response_model.dart';
import 'package:one_pos/feature/main/main_reports/receipts_and_payments_movement_report/data/models/et_movement_request_model.dart';
import 'package:one_pos/feature/main/main_reports/revenue_analysis/data/models/revenue_account_model.dart';
import 'package:one_pos/feature/main/main_reports/revenue_analysis/data/models/revenue_report_request_model.dart';
import 'package:one_pos/feature/main/main_reports/revenue_analysis/data/models/revenue_report_response_model.dart';
import 'package:one_pos/feature/main/main_reports/shared/branches/data/models/branch_model.dart';
import 'package:one_pos/feature/main/main_reports/shared/currencies/data/models/currency_model.dart';
import 'package:one_pos/feature/main/main_reports/shared/data/reports_data_source.dart';
import 'package:one_pos/feature/main/main_reports/shared/data/reports_lookup_data_source.dart';
import 'package:one_pos/feature/main/main_reports/shared/products/data/models/product_model.dart';
import 'package:one_pos/feature/main/main_reports/shared/report_sources/data/models/report_source_model.dart';
import 'package:one_pos/feature/main/main_reports/shared/store/data/models/store_model.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart'
    show CategoryDataSource, CategoryModel;

/// Every datasource call, in order ("Class.method").
final List<String> callLog = [];

/// The key argument of the last call per endpoint ("Class.method" → value),
/// so tests can assert the EXACT value that reached the endpoint wrapper.
final Map<String, Object?> lastArgs = {};

/// When set, every fake below returns Left(this).
Failure? reportFailure;

Future<Either<Failure, T>> _r<T>(String call, T Function() v) async {
  callLog.add(call);
  return reportFailure != null ? Left(reportFailure!) : Right(v());
}

class FakeReports implements MainReportsDataSource {
  BranchProfitRequestModel? last;
  SalesMovementsReportRequest? lastSales;
  ExpenseReportRequestModel? lastExpense;
  RevenueReportRequestModel? lastRevenue;
  EtMovementReportRequestModel? lastVouchers;
  BillRevenueRequestModel? lastInvoiceProfit;
  ItemProfitRequestModel? lastItemProfit;
  ItemMovementRequestModel? lastMovement;
  ItemMovementBalanceRequestModel? lastBalance;

  /// Customer name injected into the invoice-profit rows (prompt-injection
  /// test).
  String customerName = 'Jane';

  @override
  Future<Either<Failure, BranchProfitResponseModel>> getBranchProfitReport(
    BranchProfitRequestModel request,
  ) {
    last = request;
    return _r(
      'MainReportsDataSource.getBranchProfitReport',
      () => BranchProfitResponseModel.fromJson({
        'totalSales': 1000,
        'totalCost': 600,
        'totalBenifit': 400,
        'totalExpended': 100,
        'totalNetProfit': 300,
        'rows': [
          {
            'branchName': 'الرئيسي',
            'branchEName': 'Main',
            'totalSales': 1000,
            'cost': 600,
            'netProfit': 300,
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, SalesMovementsReportResponse>> getLiveSalesReport(
    SalesMovementsReportRequest request,
  ) {
    lastSales = request;
    return _r(
      'MainReportsDataSource.getLiveSalesReport',
      () => SalesMovementsReportResponse.fromJson({
        'pages': [
          {
            'cardHeaderText': 'Main',
            'cardFooterText': '',
            'lblQty': '',
            'lblVal': '',
            'lstr_PaymentMethods': 'Cash',
            'sumProfit': '120.00',
            'sumFinalValue': '1,450.50',
            'sumBliCost': '1,330.50',
            'sumProfitRatio': '',
            'sumQty': '37',
            'sumBliCostRatio': '',
            'salMov1ReportResultDtos': [],
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, ExpenseReportResponseModel>> getExpenseReport(
    ExpenseReportRequestModel request,
  ) {
    lastExpense = request;
    return _r(
      'MainReportsDataSource.getExpenseReport',
      () => ExpenseReportResponseModel.fromJson({
        'accounts': [
          {
            'accountName': 'Rent',
            'periodValues': {'2026-11': 500},
            'total': 500,
          },
          {
            'accountName': 'Salaries',
            'periodValues': {'2026-11': 1200},
            'total': 1200,
          },
        ],
        'monthlyTotals': {'2026-11': 1700},
        'grandTotal': 1700,
      }),
    );
  }

  @override
  Future<Either<Failure, RevenueReportResponseModel>> getRevenueReport(
    RevenueReportRequestModel request,
  ) {
    lastRevenue = request;
    return _r(
      'MainReportsDataSource.getRevenueReport',
      () => RevenueReportResponseModel.fromJson({
        'accounts': [
          {
            'accountName': 'Other income',
            'periodValues': {'2026-11': 80},
            'total': 80,
          },
        ],
        'monthlyTotals': {'2026-11': 80},
        'grandTotal': 80,
      }),
    );
  }

  @override
  Future<Either<Failure, EtMovementReportResponseModel>> getVouchersReport(
    EtMovementReportRequestModel request,
  ) {
    lastVouchers = request;
    return _r(
      'MainReportsDataSource.getVouchersReport',
      () => EtMovementReportResponseModel.fromJson({
        'data': [
          {
            'etDate': '2026-11-19T09:00:00',
            'etType': 'قبض',
            'enType': 'Receipt',
            'acName': 'Cash box',
            'balance': 250,
            'frmNum': 1,
            'etNumber': 77,
            'arName': 'سند قبض',
            'enName': 'Receipt voucher',
            'isPost': true,
            'entryType': 1,
            'currencyID': 1,
            'rate': 1,
          },
        ],
        'totalReceipt': 250,
        'totalPayment': 100,
      }),
    );
  }

  @override
  Future<Either<Failure, InvoiceProfitResponseModel>> getInvoiceProfitReport(
    BillRevenueRequestModel request,
  ) {
    lastInvoiceProfit = request;
    return _r(
      'MainReportsDataSource.getInvoiceProfitReport',
      () => InvoiceProfitResponseModel.fromJson({
        'totalSum': 900,
        'costSum': 600,
        'benifitSum': 300,
        'finalSum': 880,
        'discSum': 20,
        'rows': [
          {
            'blNo': 10,
            'blDate': '19/11/2026',
            'acName': customerName,
            'acEName': customerName,
            'total': 500,
            'benifit': 200,
          },
          {
            'blNo': 11,
            'blDate': '19/11/2026',
            'acName': 'Ali',
            'acEName': 'Ali',
            'total': 400,
            'benifit': 100,
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, ItemProfitResponseModel>> getItemProfitReport(
    ItemProfitRequestModel request,
  ) {
    lastItemProfit = request;
    return _r(
      'MainReportsDataSource.getItemProfitReport',
      () => ItemProfitResponseModel.fromJson({
        'startDate': '',
        'endDate': '',
        'totalQty': 5,
        'totalValue': 70,
        'totalCost': 40,
        'totalProfit': 30,
        'branchGroups': [
          {
            'branchId': 1,
            'branchName': 'Main',
            'totalQty': 5,
            'totalValue': 70,
            'totalCost': 40,
            'totalProfit': 30,
            'bills': [
              {
                'billId': 1,
                'blNo': 1,
                'items': [
                  {
                    'matId': 1,
                    'matName': 'أرز',
                    'matEName': 'Rice',
                    'qty': 3,
                    'total': 30,
                    'profit': 10,
                  },
                  {
                    'matId': 2,
                    'matName': 'زيت',
                    'matEName': 'Oil',
                    'qty': 2,
                    'total': 40,
                    'profit': 20,
                  },
                ],
              },
            ],
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, ItemMovementResponseModel>> getItemMovementReport(
    ItemMovementRequestModel request,
  ) {
    lastMovement = request;
    lastArgs['MainReportsDataSource.getItemMovementReport'] =
        request.materialId;
    return _r(
      'MainReportsDataSource.getItemMovementReport',
      () => ItemMovementResponseModel.fromJson({
        'success': true,
        'items': [
          {
            'materialId': '7',
            'materialName': 'Sugar',
            'totalInQty': 50,
            'totalOutQty': 8,
            'finalBalance': 42,
            'rows': [
              {
                'date': '01/11/2026',
                'billName': 'Purchase',
                'number': 3,
                'qty1': 50,
                'isPosted': true,
              },
              {
                'date': '18/11/2026',
                'billName': 'Sale',
                'number': 9,
                'qty1': 8,
                'isPosted': true,
              },
            ],
          },
        ],
      }),
    );
  }

  @override
  Future<Either<Failure, ItemMovementBalanceResponseModel>>
  getItemMovementBalanceReport(ItemMovementBalanceRequestModel request) {
    lastBalance = request;
    return _r(
      'MainReportsDataSource.getItemMovementBalanceReport',
      () => ItemMovementBalanceResponseModel.fromJson({
        'success': true,
        'rows': [
          {'isGroupHeader': true, 'groupName': 'Grocery', 'level': 0},
          {
            'mtid': '7',
            'mtName': 'سكر',
            'mtEName': 'Sugar',
            'bRasid': 10,
            'matEnt': 50,
            'matOut': 18,
            'afRasid': 42,
            'afTotal': 105,
          },
          {
            'mtid': '8',
            'mtName': 'ملح',
            'mtEName': 'Salt',
            'bRasid': 5,
            'matEnt': 0,
            'matOut': 3,
            'afRasid': 2,
            'afTotal': 1,
          },
        ],
      }),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeLookup implements ReportsLookupDataSource {
  @override
  Future<Either<Failure, List<BranchModel>>> getBranches({
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getBranches',
    () => [
      BranchModel.fromJson({
        'id': 1,
        'braCode': '1',
        'braName': 'الرئيسي',
        'braEName': 'Main',
        'braTel': '',
        'braAddress': '',
        'deactivated': false,
      }),
      BranchModel.fromJson({
        'id': 2,
        'braCode': '2',
        'braName': 'حولي',
        'braEName': 'Hawally',
        'braTel': '',
        'braAddress': '',
        'deactivated': false,
      }),
      BranchModel.fromJson({
        'id': 3,
        'braCode': '3',
        'braName': 'مغلق',
        'braEName': 'Closed',
        'braTel': '',
        'braAddress': '',
        'deactivated': true,
      }),
    ],
  );

  @override
  Future<Either<Failure, List<DelegateModel>>> getDelegates({
    String search = '',
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getDelegates',
    () => [
      DelegateModel.fromJson({'empId': 5, 'empName': 'Ahmed'}),
    ],
  );

  @override
  Future<Either<Failure, List<ExpenseAccountModel>>> getExpenseAccounts({
    String? search,
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getExpenseAccounts',
    () => [
      ExpenseAccountModel.fromJson({
        'id': 40,
        'name': 'General expenses',
        'code': '4',
      }),
    ],
  );

  @override
  Future<Either<Failure, List<RevenueAccountModel>>> getRevenueAccounts({
    String? search,
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getRevenueAccounts',
    () => [
      RevenueAccountModel.fromJson({'id': 50, 'name': 'Revenues', 'code': '5'}),
    ],
  );

  @override
  Future<Either<Failure, List<ReportSourceModel>>> getReportSources({
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getReportSources',
    () => [
      ReportSourceModel.fromJson({
        'frmNum': 1,
        'type': 1,
        'name': 'سند قبض',
        'eName': 'Receipt',
      }),
      ReportSourceModel.fromJson({
        'frmNum': 2,
        'type': 2,
        'name': 'سند صرف',
        'eName': 'Payment',
      }),
    ],
  );

  @override
  Future<Either<Failure, List<BillSourceModel>>> getBillSources({
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getBillSources',
    () => [
      BillSourceModel.fromJson({
        'code': 11,
        'arName': 'مبيعات',
        'latinName': 'Sales',
      }),
    ],
  );

  @override
  Future<Either<Failure, List<CurrencyModel>>> getCurrencies({
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getCurrencies',
    () => [
      CurrencyModel.fromJson({
        'currencyID': 1,
        'currencyName': 'دينار',
        'currencyEName': 'Dinar',
        'rate': 1,
        'currencySymbol': 'KWD',
      }),
    ],
  );

  @override
  Future<Either<Failure, List<ProductModel>>> getProducts({
    String? search,
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getProducts',
    () => [
      ProductModel.fromJson({
        'id': 7,
        'mtid': '7',
        'mtName': 'سكر',
        'mteName': 'Sugar',
        'groupName': '',
        'groupEName': '',
      }),
    ],
  );

  @override
  Future<Either<Failure, List<StoreModel>>> getStores({
    bool forceRefresh = false,
  }) => _r(
    'ReportsLookupDataSource.getStores',
    () => [
      StoreModel.fromJson({
        'id': 1,
        'branchID': 1,
        'codeAndArabicName': '1 - المخزن الرئيسي',
        'codeAndEnglishName': '1 - Main store',
        'stoped': false,
      }),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeBranches implements setup.BranchDataSource {
  @override
  Future<Either<Failure, List<setup.BranchModel>>> getBranches() => _r(
    'BranchDataSource.getBranches',
    () => [
      setup.BranchModel.fromJson({
        'id': 1,
        'braName': 'الرئيسي',
        'braEName': 'Main',
        'braCode': '1',
        'deactivated': false,
      }),
      setup.BranchModel.fromJson({
        'id': 2,
        'braName': 'حولي',
        'braEName': 'Hawally',
        'braCode': '2',
        'deactivated': false,
      }),
    ],
  );
}

class FakePayWays implements PayWaysDataSource {
  @override
  Future<Either<Failure, List<PayWayModel>>> getPayWays() => _r(
    'PayWaysDataSource.getPayWays',
    () => [
      PayWayModel.fromJson({
        'pwid': 1,
        'code_PW': 1,
        'name_PW': 'نقدي',
        'eName_PW': 'Cash',
        'showInSales_PW': true,
      }),
      PayWayModel.fromJson({
        'pwid': 2,
        'code_PW': 2,
        'name_PW': 'شبكة',
        'eName_PW': 'Card',
        'showInSales_PW': true,
      }),
    ],
  );
}

class FakeCategories implements CategoryDataSource {
  @override
  Future<Either<Failure, List<CategoryModel>>> getMainCategories() => _r(
    'CategoryDataSource.getMainCategories',
    () => [
      CategoryModel.fromJson({
        'CategoryId': 1,
        'CategoryArName': 'بقالة',
        'CategoryEnName': 'Grocery',
      }),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeCustomerSuppliers implements CustomerSupplierDataSource {
  @override
  Future<Either<Failure, List<CustomerSupplierModel>>> getCustomerSuppliers() =>
      _r(
        'CustomerSupplierDataSource.getCustomerSuppliers',
        () => [
          CustomerSupplierModel.fromJson({
            'acID': 55,
            'acCode': 'C-55',
            'acName': 'أحمد علي',
            'acEName': 'Ahmed Ali',
            'balance': 120.75,
            'phone1': '+965 5123 4567',
          }),
          CustomerSupplierModel.fromJson({
            'acID': 56,
            'acCode': 'C-56',
            'acName': 'أحمد حسن',
            'acEName': 'Ahmed Hassan',
            'balance': 40,
            'phone1': '',
          }),
          CustomerSupplierModel.fromJson({
            'acID': 90,
            'acCode': 'S-90',
            'acName': 'مورد الأرز',
            'acEName': 'Rice supplier',
            'balance': -300,
            'phone1': '',
          }),
        ],
      );
}

class FakeStatementSources implements CustomerAccountReportSourceDataSource {
  @override
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  getReportSources() => _r(
    'CustomerAccountReportSourceDataSource.getReportSources',
    () => [
      CustomerAccountReportSourceModel.fromJson({
        'value': 1,
        'text': 'فواتير',
        'checked': true,
      }),
      CustomerAccountReportSourceModel.fromJson({
        'value': 2,
        'text': 'سندات',
        'checked': false,
      }),
    ],
  );
}

class FakeStatement implements CustomerStatementDataSource {
  stmt.CustomerStatementRequestModel? last;
  @override
  Future<Either<Failure, List<CustomerAccountStatementResponseModel>>>
  getReport(stmt.CustomerStatementRequestModel request) {
    last = request;
    lastArgs['CustomerStatementDataSource.getReport'] =
        request.request?.selectedFromAccountDto;
    return _r(
      'CustomerStatementDataSource.getReport',
      () => [
        CustomerAccountStatementResponseModel.fromJson({
          'acCode': 'C-55',
          'acName': 'أحمد علي',
          'txtPhone': '+965 5123 4567',
          'customerAccountsReportResultDtos': [
            {
              'date': '02/11/2026',
              'document': '1',
              'billName': 'فاتورة 1',
              'debit': '100',
              'credit': '0',
              'balance': '100',
            },
            {
              'date': '10/11/2026',
              'document': '2',
              'billName': 'سند 2',
              'debit': '0',
              'credit': '30',
              'balance': '70',
            },
          ],
        }),
      ],
    );
  }
}
