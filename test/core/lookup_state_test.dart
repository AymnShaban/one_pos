import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/features/main_reports/invoices_profit/invoice_profit_imports.dart';

class _Lookup extends ReportsLookupDataSource {
  _Lookup()
    : super(
        genericDataSource: GenericDataSource(BaseApiConsumer(dio: Dio())),
        cache: LookupCache(),
      );

  final forced = <bool>[];
  Either<Failure, List<UserModel>> next = const Right([]);

  @override
  Future<Either<Failure, List<UserModel>>> getUsers({
    bool forceRefresh = false,
  }) async {
    forced.add(forceRefresh);
    return next;
  }
}

UserModel _user(String name) => UserModel.fromJson({'fullUserName': name});

void main() {
  group('LookupState on BaseState', () {
    const initial = LookupState<String, int>();

    test('a successful reload clears the previous error', () {
      final failed = initial.failed(ServerFailure(message: 'down'));
      expect(failed.status, Status.failure);
      expect(failed.errorMessage, 'down');
      final loaded = failed.loaded(['a']);
      expect(loaded.status, Status.success);
      expect(loaded.errorMessage, isNull);
      expect(loaded.failure, isNull);
    });

    test('loading clears a stale error but keeps the list', () {
      final s = initial.loaded(['a']).failed(ServerFailure(message: 'x'));
      final loading = s.loading();
      expect(loading.isLoading, isTrue);
      expect(loading.errorMessage, isNull);
      expect(loading.items, ['a']);
    });

    test('selection is kept or cleared explicitly', () {
      final picked = initial.loaded(['a', 'b']).select(2);
      expect(picked.selected, 2);
      expect(picked.selection, {2});
      expect(picked.loaded(['c'], keepSelection: true).selected, 2);
      expect(picked.loaded(['c']).selected, isNull);
      expect(picked.loaded(['c']).selection, isEmpty);
    });

    test('selectedWhere resolves the selected item', () {
      final s = const LookupState<String, int>().loaded(['x', 'yy']).select(2);
      expect(s.selectedWhere((v) => v.length), 'yy');
    });
  });

  group('UsersBloc', () {
    test('PERF-003: forceRefresh reaches the data source', () async {
      final ds = _Lookup();
      final bloc = UsersBloc(dataSource: ds);
      bloc.add(const LoadUsers());
      await bloc.stream.firstWhere((s) => s.isSuccess);
      bloc.add(const LoadUsers(forceRefresh: true));
      await bloc.stream.firstWhere((s) => s.isLoading);
      await bloc.stream.firstWhere((s) => s.isSuccess);
      expect(ds.forced, [false, true]);
      await bloc.close();
    });

    test('a retry after failure shows the list without the old error', () async {
      final ds = _Lookup()..next = Left(ServerFailure(message: 'down'));
      final bloc = UsersBloc(dataSource: ds);
      bloc.add(const LoadUsers());
      await bloc.stream.firstWhere((s) => s.isFailure);
      ds.next = Right([_user('Ali'), _user('Sara')]);
      bloc.add(const LoadUsers());
      final s = await bloc.stream.firstWhere((s) => s.isSuccess);
      expect(s.users.length, 2);
      expect(s.errorMessage, isNull);
      bloc.add(const SelectUser(userName: 'Sara'));
      final picked = await bloc.stream.first;
      expect(picked.selectedUser?.fullUserName, 'Sara');
      expect(picked.selectedUserNames, {'Sara'});
      bloc.add(const SelectUser(userName: 'Nobody'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedUserName, 'Sara');
      await bloc.close();
    });
  });
}
