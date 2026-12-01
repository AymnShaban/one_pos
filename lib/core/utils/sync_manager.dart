import 'dart:async';

typedef SyncCallback = Future<void> Function();

class SyncManager {
  SyncManager({Stream<bool> Function()? connectivity})
    : _connectivity = connectivity;

  final Stream<bool> Function()? _connectivity;
  StreamSubscription<bool>? _subscription;
  final List<SyncCallback> _syncCallbacks = [];

  void registerSyncCallback(SyncCallback callback) {
    _syncCallbacks.add(callback);
    _subscription ??= _connectivity?.call().listen((hasInternet) {
      if (hasInternet) syncAll();
    });
  }

  void unregisterSyncCallback(SyncCallback callback) {
    _syncCallbacks.remove(callback);
  }

  Future<void> syncAll() async {
    for (final callback in List.of(_syncCallbacks)) {
      await callback();
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _syncCallbacks.clear();
  }
}
