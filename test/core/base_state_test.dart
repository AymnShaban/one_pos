// API-017: BaseState.copyWith can clear nullable fields; a successful page
// load drops a previous error (REAL PaginationHandler).
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/helper/helper.dart';
import 'package:one_pos/core/helper/paginatation_helper.dart';

class _C extends Cubit<BaseState<int>> {
  _C() : super(const BaseState<int>());
}

class _NoCache implements IPaginatedCache<int> {
  @override
  Future<void> cachePage(List<int> items, {String? cacheKey}) async {}
  @override
  Future<List<int>> getCachedPage({String? cacheKey}) async => const [];
  @override
  Future<void> clearSavedKeys() async {}
}

void main() {
  test('clearError / clearData reset nullable fields; default keeps them', () {
    final s = BaseState<int>(
      errorMessage: 'old',
      failure: ServerFailure(message: 'x'),
      data: 1,
    );
    expect(s.copyWith().errorMessage, 'old');
    final c = s.copyWith(clearError: true, clearData: true);
    expect(c.errorMessage, isNull);
    expect(c.failure, isNull);
    expect(c.data, isNull);
  });

  test('a success after a failure no longer carries the old error', () async {
    final cubit = _C();
    final h = PaginationHandler<int, _C>(bloc: cubit, cache: _NoCache());
    await h.loadFirstPage(
      (p, l, [x]) async => Left(ServerFailure(message: 'boom')),
    );
    expect(cubit.state.errorMessage, 'boom');
    await h.loadFirstPage((p, l, [x]) async => const Right([1]));
    expect(cubit.state.status, Status.success);
    expect(cubit.state.errorMessage, isNull);
    await cubit.close();
  });
}
