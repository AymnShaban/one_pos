// API-008: an older response arriving last must not replace newer results.
// REAL InvoiceSetupBloc and CustomersBloc with fake data sources.

import 'package:dio/dio.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/feature/main/invoice_setup/invoice_setup_imports.dart';
import 'package:one_pos/core/http/api_consumer.dart';
import 'package:one_pos/feature/main/main_reports/invoices_profit/invoice_profit_imports.dart'
    hide CurrencyModel;

class _Patterns implements InvoiceSetupDataSource {
  final gates = <int, Completer<Either<Failure, List<InvoicePatternModel>>>>{};
  @override
  Future<Either<Failure, List<InvoicePatternModel>>> getPatternsByBranch(
    int branchId,
  ) {
    return (gates[branchId] = Completer()).future;
  }

  @override
  Future<Either<Failure, List<CurrencyModel>>> getCurrencies() async =>
      const Right([]);
}

InvoicePatternModel _pattern(int id) => InvoicePatternModel(
  patternId: id,
  patternName: 'p$id',
  patternEnglishName: 'p$id',
);

class _Lookup extends ReportsLookupDataSource {
  _Lookup()
    : super(
        genericDataSource: GenericDataSource(BaseApiConsumer(dio: Dio())),
        cache: LookupCache(),
      );
  final gates = <String, Completer<Either<Failure, List<CustomerModel>>>>{};
  @override
  Future<Either<Failure, List<CustomerModel>>> getCustomers({
    String? search,
    bool forceRefresh = false,
  }) => (gates[search ?? ''] = Completer()).future;
}

void main() {
  test(
    'patterns of an earlier branch never replace the current branch',
    () async {
      final ds = _Patterns();
      final bloc = InvoiceSetupBloc(dataSource: ds);
      bloc.add(const LoadPatternsByBranch(branchId: 1));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LoadPatternsByBranch(branchId: 2));
      await Future<void>.delayed(Duration.zero);

      ds.gates[2]!.complete(Right([_pattern(20)]));
      await bloc.stream.firstWhere((s) => s.patternsStatus == Status.success);
      ds.gates[1]!.complete(Right([_pattern(10)])); // stale, arrives last
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.patterns.map((p) => p.patternId), [20]);
      expect(bloc.state.selectedPatternId, 20);
      await bloc.close();
    },
  );

  test('an older customer search arriving last is ignored', () async {
    final ds = _Lookup();
    final bloc = CustomersBloc(dataSource: ds);
    bloc.add(const LoadCustomers(search: 'a'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const LoadCustomers(search: 'ab'));
    await Future<void>.delayed(Duration.zero);

    ds.gates['ab']!.complete(const Right([]));
    await bloc.stream.firstWhere((s) => s.status == Status.success);
    ds.gates['a']!.complete(Left(ServerFailure(message: 'stale')));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(bloc.state.status, Status.success);
    await bloc.close();
  });
}
