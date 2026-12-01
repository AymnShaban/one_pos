import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/customer_account_statement/customer_account_imports.dart';
import 'package:one_pos/features/customer_account_statement/data/models/report_source_request_model.dart';
import 'package:one_pos/features/customer_account_statement/presentation/manager/customer_account_bloc/customer_account_event.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/branch_profit_import.dart';
import 'package:one_pos/features/main_reports/expense_analysis/expense_analysis_imports.dart';
import 'package:one_pos/features/main_reports/invoices_profit/invoice_profit_imports.dart';
import 'package:one_pos/features/main_reports/item_movement_balance/item_movement_balance_import.dart';
import 'package:one_pos/features/main_reports/item_profit_report/item_profit_import.dart';
import 'package:one_pos/features/main_reports/items_movement/items_movement_import.dart';
import 'package:one_pos/features/main_reports/live_sales_report/live_sales_report_imports.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/receipts_and_payments_movement_report_import.dart';
import 'package:one_pos/features/main_reports/revenue_analysis/revenue_analysis_import.dart';

// TEST-006: every report bloc is exercised through a fake data source whose
// calls stay pending until the test answers them, so ordering (stale
// responses, closing mid-request) is deterministic. Requests and responses are
// opaque fakes: the blocs must pass them through untouched.

class _Ds extends Fake
    implements MainReportsDataSource, CustomerStatementDataSource {
  final requests = <Object>[];
  final _pending = <Completer<Either<Failure, Object?>>>[];

  Future<Either<Failure, T>> _hold<T>(Object request) async {
    requests.add(request);
    final call = Completer<Either<Failure, Object?>>();
    _pending.add(call);
    final result = await call.future;
    return result.fold((f) => Left(f), (v) => Right(v as T));
  }

  void succeed(int call, Object? value) =>
      _pending[call].complete(Right(value));

  void fail(int call, String message) =>
      _pending[call].complete(Left(ServerFailure(message: message)));

  @override
  Future<Either<Failure, BranchProfitResponseModel>> getBranchProfitReport(
    BranchProfitRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, ExpenseReportResponseModel>> getExpenseReport(
    ExpenseReportRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, RevenueReportResponseModel>> getRevenueReport(
    RevenueReportRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, InvoiceProfitResponseModel>> getInvoiceProfitReport(
    BillRevenueRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, ItemProfitResponseModel>> getItemProfitReport(
    ItemProfitRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, ItemMovementBalanceResponseModel>>
  getItemMovementBalanceReport(ItemMovementBalanceRequestModel request) =>
      _hold(request);

  @override
  Future<Either<Failure, EtMovementReportResponseModel>> getVouchersReport(
    EtMovementReportRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, SalesMovementsReportResponse>> getLiveSalesReport(
    SalesMovementsReportRequest request,
  ) => _hold(request);

  @override
  Future<Either<Failure, ItemMovementResponseModel>> getItemMovementReport(
    ItemMovementRequestModel request,
  ) => _hold(request);

  @override
  Future<Either<Failure, List<CustomerAccountStatementResponseModel>>>
  getReport(CustomerStatementRequestModel request) => _hold(request);
}

class _BpReq extends Fake implements BranchProfitRequestModel {}

class _BpRes extends Fake implements BranchProfitResponseModel {}

class _ExReq extends Fake implements ExpenseReportRequestModel {}

class _ExRes extends Fake implements ExpenseReportResponseModel {}

class _RvReq extends Fake implements RevenueReportRequestModel {}

class _RvRes extends Fake implements RevenueReportResponseModel {}

class _IpReq extends Fake implements BillRevenueRequestModel {}

class _IpRes extends Fake implements InvoiceProfitResponseModel {}

class _ItReq extends Fake implements ItemProfitRequestModel {}

class _ItRes extends Fake implements ItemProfitResponseModel {}

class _BalReq extends Fake implements ItemMovementBalanceRequestModel {}

class _BalRes extends Fake implements ItemMovementBalanceResponseModel {}

class _VoReq extends Fake implements EtMovementReportRequestModel {}

class _VoRes extends Fake implements EtMovementReportResponseModel {}

class _ImReq extends Fake implements ItemMovementRequestModel {}

class _ImRes extends Fake implements ItemMovementResponseModel {}

class _StReq extends Fake implements CustomerStatementRequestModel {}

class _StRow extends Fake implements CustomerAccountStatementResponseModel {}

class _LsPage extends Fake implements SalesMovementsReportPage {}

/// How one report bloc is driven and observed.
class _Report {
  const _Report({
    required this.name,
    required this.build,
    required this.load,
    required this.response,
    required this.status,
    required this.error,
    required this.payload,
    this.clear,
    this.storedOf,
  });

  final String name;
  final BlocBase<dynamic> Function(_Ds ds) build;

  /// Dispatches the report's load event and returns the request it carries
  /// (null when the bloc builds the request itself).
  final Object? Function(BlocBase<dynamic> bloc) load;
  final Object? Function() response;
  final Status Function(dynamic state) status;
  final String? Function(dynamic state) error;

  /// What the screen renders: the stored response.
  final Object? Function(dynamic state) payload;

  /// Maps a stored response back to the data source's raw value.
  final Object? Function(Object? raw)? storedOf;
  final void Function(BlocBase<dynamic> bloc)? clear;
}

final _reports = <_Report>[
  _Report(
    name: 'BranchProfitBloc',
    build: (ds) => BranchProfitBloc(dataSource: ds),
    load: (b) {
      final r = _BpReq();
      (b as BranchProfitBloc).add(LoadBranchProfitReport(request: r));
      return r;
    },
    response: _BpRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as BranchProfitBloc).add(ClearBranchProfitReport()),
  ),
  _Report(
    name: 'ExpenseReportBloc',
    build: (ds) => ExpenseReportBloc(dataSource: ds),
    load: (b) {
      final r = _ExReq();
      (b as ExpenseReportBloc).add(LoadExpenseReport(request: r));
      return r;
    },
    response: _ExRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.reportData,
    clear: (b) => (b as ExpenseReportBloc).add(ClearExpenseReport()),
  ),
  _Report(
    name: 'RevenueReportBloc',
    build: (ds) => RevenueReportBloc(dataSource: ds),
    load: (b) {
      final r = _RvReq();
      (b as RevenueReportBloc).add(LoadRevenueReport(request: r));
      return r;
    },
    response: _RvRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.reportData,
    clear: (b) => (b as RevenueReportBloc).add(ClearRevenueReport()),
  ),
  _Report(
    name: 'InvoiceProfitBloc',
    build: (ds) => InvoiceProfitBloc(dataSource: ds),
    load: (b) {
      final r = _IpReq();
      (b as InvoiceProfitBloc).add(LoadInvoiceProfitReport(request: r));
      return r;
    },
    response: _IpRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as InvoiceProfitBloc).add(ClearInvoiceProfitReport()),
  ),
  _Report(
    name: 'ItemProfitBloc',
    build: (ds) => ItemProfitBloc(dataSource: ds),
    load: (b) {
      final r = _ItReq();
      (b as ItemProfitBloc).add(LoadItemProfitReport(request: r));
      return r;
    },
    response: _ItRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as ItemProfitBloc).add(ClearItemProfitReport()),
  ),
  _Report(
    name: 'ItemMovementBalanceBloc',
    build: (ds) => ItemMovementBalanceBloc(dataSource: ds),
    load: (b) {
      final r = _BalReq();
      (b as ItemMovementBalanceBloc).add(
        LoadItemMovementBalanceReport(request: r),
      );
      return r;
    },
    response: _BalRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as ItemMovementBalanceBloc).add(
      const ClearItemMovementBalanceReport(),
    ),
  ),
  _Report(
    name: 'VouchersBloc',
    build: (ds) => VouchersBloc(dataSource: ds),
    load: (b) {
      final r = _VoReq();
      (b as VouchersBloc).add(LoadVouchersReport(request: r));
      return r;
    },
    response: _VoRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as VouchersBloc).add(ClearVouchersReport()),
  ),
  _Report(
    name: 'ItemMovementBloc',
    build: (ds) => ItemMovementBloc(dataSource: ds),
    load: (b) {
      final r = _ImReq();
      (b as ItemMovementBloc).add(LoadItemMovementReport(request: r));
      return r;
    },
    response: _ImRes.new,
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as ItemMovementBloc).add(const ClearItemMovementReport()),
  ),
  _Report(
    name: 'CustomerStatementReportBloc',
    build: (ds) => CustomerStatementReportBloc(dataSource: ds),
    load: (b) {
      final r = _StReq();
      (b as CustomerStatementReportBloc).add(
        LoadCustomerStatementReport(request: r),
      );
      return r;
    },
    response: () => <CustomerAccountStatementResponseModel>[_StRow()],
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.data,
    clear: (b) => (b as CustomerStatementReportBloc).add(
      const ClearCustomerStatementReport(),
    ),
  ),
  _Report(
    name: 'LiveSalesReportBloc',
    build: (ds) => LiveSalesReportBloc(dataSource: ds),
    load: (b) {
      (b as LiveSalesReportBloc).add(
        LoadLiveSalesReport(
          fromDate: DateTime(2026, 11, 1),
          toDate: DateTime(2026, 11, 26),
          branchIds: const [1, 2],
        ),
      );
      return null;
    },
    response: () => SalesMovementsReportResponse(pages: [_LsPage()]),
    status: (s) => s.status,
    error: (s) => s.errorMessage,
    payload: (s) => s.items,
    storedOf: (raw) => (raw as SalesMovementsReportResponse).pages,
  ),
];

void main() {
  for (final report in _reports) {
    _contract(report);
  }

  group('LiveSalesReportBloc', () {
    test('passes the selected filters to the request unchanged', () async {
      final ds = _Ds();
      final bloc = LiveSalesReportBloc(dataSource: ds);
      bloc.add(
        LoadLiveSalesReport(
          fromDate: DateTime(2026, 11, 1),
          toDate: DateTime(2026, 11, 26),
          branchIds: const [3, 5],
          delegateIds: const [9],
          allBranchesChecked: false,
          showSalesManChecked: false,
          cultureName: 'en',
        ),
      );
      await pumpEventQueue();
      final request = ds.requests.single as SalesMovementsReportRequest;
      expect(request.fromDate, DateTime(2026, 11, 1));
      expect(request.toDate, DateTime(2026, 11, 26));
      expect(request.branchIds, [3, 5]);
      expect(request.delegateIds, [9]);
      expect(request.allBranchesChecked, isFalse);
      expect(request.showSalesManChecked, isFalse);
      expect(request.cultureName, 'en');
      ds.succeed(0, const SalesMovementsReportResponse(pages: []));
      await pumpEventQueue();
      expect(bloc.state.isEmpty, isTrue, reason: 'no pages → empty result');
      await bloc.close();
    });
  });

  test(
    'CustomerStatementReportBloc: an empty statement is a success',
    () async {
      final ds = _Ds();
      final bloc = CustomerStatementReportBloc(dataSource: ds);
      bloc.add(LoadCustomerStatementReport(request: _StReq()));
      await pumpEventQueue();
      ds.succeed(0, const <CustomerAccountStatementResponseModel>[]);
      await pumpEventQueue();
      expect(bloc.state.status, Status.success);
      expect(bloc.state.data, isEmpty);
      await bloc.close();
    },
  );
}

void _contract(_Report r) {
  Object? stored(Object? raw) => r.storedOf?.call(raw) ?? raw;

  group(r.name, () {
    late _Ds ds;
    late BlocBase<dynamic> bloc;
    late List<dynamic> states;
    late StreamSubscription<dynamic> sub;

    setUp(() {
      ds = _Ds();
      bloc = r.build(ds);
      states = [];
      sub = bloc.stream.listen(states.add);
    });

    tearDown(() async {
      await sub.cancel();
      if (!bloc.isClosed) await bloc.close();
    });

    test('starts idle and sends nothing', () {
      expect(r.status(bloc.state), Status.initial);
      expect(ds.requests, isEmpty);
    });

    test('loading → success with the exact response', () async {
      final request = r.load(bloc);
      await pumpEventQueue();
      expect(r.status(states.last), Status.loading);
      expect(ds.requests, hasLength(1));
      if (request != null) expect(ds.requests.single, same(request));

      final response = r.response();
      ds.succeed(0, response);
      await pumpEventQueue();
      expect(r.status(bloc.state), Status.success);
      expect(r.payload(bloc.state), same(stored(response)));
      expect(r.error(bloc.state), isNull);
      expect(states.map(r.status), [Status.loading, Status.success]);
    });

    test('failure keeps the message; a successful retry clears it', () async {
      r.load(bloc);
      await pumpEventQueue();
      ds.fail(0, 'down');
      await pumpEventQueue();
      expect(r.status(bloc.state), Status.failure);
      expect(r.error(bloc.state), 'down');

      r.load(bloc);
      await pumpEventQueue();
      expect(r.status(bloc.state), Status.loading);
      final response = r.response();
      ds.succeed(1, response);
      await pumpEventQueue();
      expect(r.status(bloc.state), Status.success);
      expect(r.error(bloc.state), isNull, reason: 'API-017: no stale error');
      expect(r.payload(bloc.state), same(stored(response)));
    });

    test('a newer request wins over a slower stale one', () async {
      r.load(bloc);
      r.load(bloc);
      await pumpEventQueue();
      expect(ds.requests, hasLength(2));
      final fresh = r.response();
      ds.succeed(1, fresh);
      await pumpEventQueue();
      ds.succeed(0, r.response());
      await pumpEventQueue();
      expect(r.payload(bloc.state), same(stored(fresh)));
      expect(states.where((s) => r.status(s) == Status.success), hasLength(1));
    });

    test('closing while a request is pending emits nothing more', () async {
      r.load(bloc);
      await pumpEventQueue();
      final before = states.length;
      await bloc.close();
      ds.succeed(0, r.response());
      await pumpEventQueue();
      expect(states, hasLength(before));
      expect(r.status(bloc.state), Status.loading);
    });

    if (r.clear != null) {
      test('clear returns to idle without a request', () async {
        r.load(bloc);
        await pumpEventQueue();
        ds.succeed(0, r.response());
        await pumpEventQueue();
        r.clear!(bloc);
        await pumpEventQueue();
        expect(r.status(bloc.state), Status.initial);
        expect(r.payload(bloc.state), isNull);
        expect(ds.requests, hasLength(1));
      });
    }
  });
}
