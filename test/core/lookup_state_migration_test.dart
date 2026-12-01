import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/features/customer_account_statement/customer_account_imports.dart'
    show
        CustomerAccountReportSourceBloc,
        CustomerAccountReportSourceDataSource,
        CustomerAccountReportSourceModel,
        LoadCustomerAccountReportSources,
        RefreshableReportSources;
import 'package:one_pos/features/main_reports/items_movement/items_movement_import.dart';
import 'package:one_pos/features/main_reports/shared/branches/branches_import.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/receipts_and_payments_movement_report_import.dart';

class _Lookup extends ReportsLookupDataSource {
  _Lookup()
    : super(
        genericDataSource: GenericDataSource(BaseApiConsumer(dio: Dio())),
        cache: LookupCache(),
      );

  final forced = <String, List<bool>>{};
  bool fail = false;

  void _log(String key, bool force) => (forced[key] ??= []).add(force);

  @override
  Future<Either<Failure, List<ReportSourceModel>>> getReportSources({
    bool forceRefresh = false,
  }) async {
    _log('sources', forceRefresh);
    if (fail) return Left(ServerFailure(message: 'down'));
    return Right([
      ReportSourceModel.fromJson(const {'frmNum': 4, 'name': 'a'}),
      ReportSourceModel.fromJson(const {'frmNum': 7, 'name': 'b'}),
    ]);
  }

  @override
  Future<Either<Failure, List<MTIReportSourceModel>>> getMtiReportSources({
    bool forceRefresh = false,
  }) async {
    _log('mti', forceRefresh);
    return Right([
      MTIReportSourceModel.fromJson(const {'name': 'x'}),
      MTIReportSourceModel.fromJson(const {'name': 'y'}),
    ]);
  }

  @override
  Future<Either<Failure, List<DeliveredToModel>>> getDeliveredTo({
    String? search,
    bool forceRefresh = false,
  }) async {
    _log('delivered', forceRefresh);
    return Right([
      DeliveredToModel.fromJson(const {'name': 'Ali'}),
    ]);
  }

  @override
  Future<Either<Failure, List<BranchModel>>> getBranches({
    bool forceRefresh = false,
  }) async {
    _log('branches', forceRefresh);
    if (fail) return Left(ServerFailure(message: 'down'));
    return Right([BranchModel.fromJson(const {})]);
  }

  @override
  Future<Either<Failure, List<CurrencyModel>>> getCurrencies({
    bool forceRefresh = false,
  }) async {
    _log('currencies', forceRefresh);
    if (fail) return Left(ServerFailure(message: 'down'));
    return Right([CurrencyModel.fromJson(const {})]);
  }
}

Future<S> _settled<S>(Stream<S> stream, bool Function(S) done) =>
    stream.firstWhere(done).timeout(const Duration(seconds: 5));

class _StatementSources implements CustomerAccountReportSourceDataSource {
  final calls = <String>[];

  @override
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  getReportSources() async {
    calls.add('get');
    return const Right([]);
  }
}

class _RefreshableSources extends _StatementSources
    implements RefreshableReportSources {
  @override
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  refreshReportSources() async {
    calls.add('refresh');
    return const Right([]);
  }
}

void main() {
  test('ReportSourceBloc preselects the first and all sources', () async {
    final bloc = ReportSourceBloc(dataSource: _Lookup());
    bloc.add(const LoadReportSources());
    final s = await _settled(bloc.stream, (s) => s.isSuccess);
    expect(s.selectedItem, 4);
    expect(s.selectedItems, {4, 7});
    expect(s.selectedReportSource?.frmNum, 4);
    await bloc.close();
  });

  test(
    'ReportSourceBloc: a retry clears the old error, forceRefresh passes',
    () async {
      final ds = _Lookup()..fail = true;
      final bloc = ReportSourceBloc(dataSource: ds);
      bloc.add(const LoadReportSources());
      final failed = await _settled(bloc.stream, (s) => s.isFailure);
      expect(failed.errorMessage, 'down');
      ds.fail = false;
      bloc.add(const LoadReportSources(forceRefresh: true));
      final ok = await _settled(bloc.stream, (s) => s.isSuccess);
      expect(ok.errorMessage, isNull);
      expect(ds.forced['sources'], [false, true]);
      await bloc.close();
    },
  );

  test('MTIReportSourceBloc keeps its multi-select toggle behaviour', () async {
    final bloc = MTIReportSourceBloc(dataSource: _Lookup());
    bloc.add(const LoadMTIReportSources());
    await _settled(bloc.stream, (s) => s.isSuccess);
    final third = bloc.stream.take(3).last;
    bloc.add(const SelectMTIReportSource(name: 'x'));
    bloc.add(const SelectMTIReportSource(name: 'y'));
    bloc.add(const SelectMTIReportSource(name: 'x'));
    final s = await third.timeout(const Duration(seconds: 5));
    expect(s.selectedItem, 'x');
    expect(s.selectedItems, {'y'});
    await bloc.close();
  });

  test('DeliveredToBloc selects by name and forwards forceRefresh', () async {
    final ds = _Lookup();
    final bloc = DeliveredToBloc(dataSource: ds);
    bloc.add(const LoadDeliveredTo(forceRefresh: true));
    await _settled(bloc.stream, (s) => s.isSuccess);
    bloc.add(const SelectDeliveredTo(name: 'Ali'));
    final s = await _settled(bloc.stream, (s) => s.selectedItem == 'Ali');
    expect(s.selectedDeliveredTo?.name, 'Ali');
    expect(ds.forced['delivered'], [true]);
    await bloc.close();
  });

  test('Branches and Currencies forward forceRefresh to the cache', () async {
    final ds = _Lookup();
    final branches = BranchesBloc(dataSource: ds);
    final currencies = CurrenciesBloc(dataSource: ds);
    final settled = Future.wait([
      _settled(branches.stream, (s) => s.status == Status.success),
      _settled(currencies.stream, (s) => s.status == Status.success),
    ]);
    branches.add(const LoadBranches(forceRefresh: true));
    currencies.add(const LoadCurrencies());
    await settled;
    expect(ds.forced['branches'], [true]);
    expect(ds.forced['currencies'], [false]);
    await branches.close();
    await currencies.close();
  });

  // API-017: a successful retry must clear the previous failure message.
  test('Currencies: a retry clears the old error', () async {
    final ds = _Lookup()..fail = true;
    final bloc = CurrenciesBloc(dataSource: ds);
    bloc.add(const LoadCurrencies());
    final failed = await _settled(
      bloc.stream,
      (s) => s.status == Status.failure,
    );
    expect(failed.errorMessage, 'down');
    ds.fail = false;
    bloc.add(const LoadCurrencies(forceRefresh: true));
    final loading = await _settled(
      bloc.stream,
      (s) => s.status == Status.loading,
    );
    expect(loading.errorMessage, isNull);
    final ok = await _settled(bloc.stream, (s) => s.status == Status.success);
    expect(ok.errorMessage, isNull);
    await bloc.close();
  });

  test('Branches: a retry clears the old error', () async {
    final ds = _Lookup()..fail = true;
    final bloc = BranchesBloc(dataSource: ds);
    bloc.add(const LoadBranches());
    final failed = await _settled(
      bloc.stream,
      (s) => s.status == Status.failure,
    );
    expect(failed.errorMessage, 'down');
    ds.fail = false;
    bloc.add(const LoadBranches(forceRefresh: true));
    final ok = await _settled(bloc.stream, (s) => s.status == Status.success);
    expect(ok.errorMessage, isNull);
    await bloc.close();
  });

  test(
    'statement sources: forceRefresh uses the refresh path when available',
    () async {
      final refreshable = _RefreshableSources();
      final plain = _StatementSources();
      for (final ds in [refreshable, plain]) {
        final bloc = CustomerAccountReportSourceBloc(dataSource: ds);
        final done = _settled(bloc.stream, (s) => s.isSuccess);
        bloc.add(const LoadCustomerAccountReportSources(forceRefresh: true));
        await done;
        await bloc.close();
      }
      expect(refreshable.calls, ['refresh']);
      expect(plain.calls, ['get']);
    },
  );
}
