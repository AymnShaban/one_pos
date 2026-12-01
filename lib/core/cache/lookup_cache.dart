import '../errors/either.dart';
import '../errors/failure.dart';

class LookupCache {
  LookupCache({
    this.ttl = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static final LookupCache instance = LookupCache();

  final Duration ttl;
  final DateTime Function() _now;
  final Map<String, _CacheEntry> _entries = {};
  final Map<String, Future<Either<Failure, dynamic>>> _inFlight = {};

  int _generation = 0;

  int get generation => _generation;

  Future<Either<Failure, T>> resolve<T>(
    String key,
    Future<Either<Failure, T>> Function() fetch, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final entry = _entries[key];
      if (entry != null && !entry.isExpired(ttl, _now())) {
        return Right(entry.value as T);
      }
      final pending = _inFlight[key];
      if (pending != null) {
        final result = await pending;
        return result.fold((l) => Left(l), (r) => Right(r as T));
      }
    }

    final generation = _generation;
    final future = fetch();
    _inFlight[key] = future;
    try {
      final result = await future;
      if (generation == _generation) {
        result.fold(
          (_) => _entries.remove(key),
          (value) => _entries[key] = _CacheEntry(value, _now()),
        );
      }
      return result;
    } finally {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    }
  }

  void invalidate(String key) => _entries.remove(key);

  void clear() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }
}

class _CacheEntry {
  const _CacheEntry(this.value, this.storedAt);

  final Object? value;
  final DateTime storedAt;

  bool isExpired(Duration ttl, DateTime now) => now.difference(storedAt) > ttl;
}
