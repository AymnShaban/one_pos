import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart';

class _FakeDs implements InvoiceCollectionDataSource {
  final gate = Completer<void>();
  List<Map<String, dynamic>> payWays = [
    {'Code_PW': 1, 'Name_PW': 'Cash'},
    {'Code_PW': 2, 'Name_PW': 'Card'},
  ];

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getCurrencies() async {
    await gate.future;
    return const Right([
      {'CurrencyID': 1, 'Rate': 1.0},
      {'CurrencyID': 2, 'Rate': 3.75},
    ]);
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getPayWays() async =>
      Right(payWays);

  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypes() async =>
      const Right([]);
  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypesByBranch(
    int b,
  ) async => const Right([]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('edit pre-fill made during the load survives it', () async {
    final ds = _FakeDs();
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    bloc.add(const LoadCollectionSetupData());
    bloc
      ..add(const CollectionCurrencyChanged(currencyId: 2, rate: 3.75))
      ..add(const CollectionPayWayChanged(2));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    ds.gate.complete();
    await bloc.stream.firstWhere((s) => s.payWaysStatus == Status.success);

    expect(bloc.state.selectedCurrencyId, 2);
    expect(bloc.state.selectedCurrencyRate, 3.75);
    expect(bloc.state.selectedCodePw, 2);
    await bloc.close();
  });

  test('without a choice the first item is the default', () async {
    final ds = _FakeDs()..gate.complete();
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    bloc.add(const LoadCollectionSetupData());
    await bloc.stream.firstWhere((s) => s.payWaysStatus == Status.success);
    expect(bloc.state.selectedCurrencyId, 1);
    expect(bloc.state.selectedCodePw, 1);
    await bloc.close();
  });

  test('a null Code_PW does not crash the load', () async {
    final ds = _FakeDs()
      ..gate.complete()
      ..payWays = [
        {'Code_PW': null, 'Name_PW': 'Broken'},
        {'Code_PW': 4, 'Name_PW': 'Bank'},
      ];
    final bloc = InvoiceCollectionBloc(dataSource: ds);
    bloc.add(const LoadCollectionSetupData());
    await bloc.stream.firstWhere((s) => s.payWaysStatus == Status.success);
    expect(bloc.state.selectedCodePw, 4);
    await bloc.close();
  });
}
