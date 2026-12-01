import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';

void main() {
  group('LookupCache', () {
    late LookupCache cache;
    late int calls;

    Future<Either<Failure, List<int>>> fetchOk() async {
      calls++;
      await Future<void>.delayed(Duration.zero);
      return Right([calls]);
    }

    setUp(() {
      cache = LookupCache(ttl: const Duration(minutes: 10));
      calls = 0;
    });

    test('returns cached value on second call', () async {
      await cache.resolve('k', fetchOk);
      final second = await cache.resolve('k', fetchOk);
      expect(calls, 1);
      expect(second.getOrThrow(), [1]);
    });

    test('deduplicates concurrent requests for the same key', () async {
      final results = await Future.wait([
        cache.resolve('k', fetchOk),
        cache.resolve('k', fetchOk),
        cache.resolve('k', fetchOk),
      ]);
      expect(calls, 1);
      expect(results.every((r) => r.isSuccess), isTrue);
    });

    test('does not cache failures', () async {
      await cache.resolve<List<int>>('k', () async {
        calls++;
        return Left(ServerFailure(message: 'boom'));
      });
      await cache.resolve('k', fetchOk);
      expect(calls, 2);
    });

    test('forceRefresh bypasses the cache', () async {
      await cache.resolve('k', fetchOk);
      final refreshed = await cache.resolve('k', fetchOk, forceRefresh: true);
      expect(calls, 2);
      expect(refreshed.getOrThrow(), [2]);
    });

    test('clear and invalidate drop cached entries', () async {
      await cache.resolve('a', fetchOk);
      await cache.resolve('b', fetchOk);
      cache.invalidate('a');
      await cache.resolve('a', fetchOk);
      expect(calls, 3);
      cache.clear();
      await cache.resolve('b', fetchOk);
      expect(calls, 4);
    });

    test('expired entries are refetched', () async {
      var now = DateTime(2026, 1, 1, 9);
      final clockCache = LookupCache(
        ttl: const Duration(minutes: 10),
        clock: () => now,
      );
      await clockCache.resolve('k', fetchOk);
      now = now.add(const Duration(minutes: 9));
      await clockCache.resolve('k', fetchOk);
      expect(calls, 1);
      now = now.add(const Duration(minutes: 2));
      await clockCache.resolve('k', fetchOk);
      expect(calls, 2);
    });
  });
}
