part of '../../new_invoice_imports.dart';

abstract class _PrinterLinkKeeper {
  _PrinterLinkKeeper({
    required this.idleDisconnect,
    required this.pausedDisconnect,
  });

  final Duration idleDisconnect;

  final Duration pausedDisconnect;

  _PrinterLifecycle? _lifecycle;
  Timer? _releaseTimer;
  int _busy = 0;
  bool _releaseWhenIdle = false;

  String? _connectedMac;

  Future<Either<Failure, bool>> disconnect();

  Either<Failure, bool> _track(String mac, Either<Failure, bool> r) {
    _connectedMac = r.fold((_) => null, (_) => mac);
    if (_connectedMac != null) _armIdleRelease();
    return r;
  }

  void watchAppLifecycle() {
    if (_lifecycle != null) return;
    _lifecycle = _PrinterLifecycle(this);
    WidgetsBinding.instance.addObserver(_lifecycle!);
  }

  void dispose() {
    _releaseTimer?.cancel();
    final observer = _lifecycle;
    if (observer != null) WidgetsBinding.instance.removeObserver(observer);
    _lifecycle = null;
  }

  void _armIdleRelease() {
    _releaseTimer?.cancel();
    if (_busy > 0 || _connectedMac == null) return;
    _releaseTimer = Timer(idleDisconnect, _releaseLink);
  }

  void _releaseLink() {
    _releaseTimer?.cancel();
    if (_connectedMac == null) return;
    if (_busy > 0) {
      _releaseWhenIdle = true;
      return;
    }
    unawaited(disconnect());
  }

  @visibleForTesting
  void handleLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_connectedMac == null) return;
      _releaseTimer?.cancel();
      _releaseTimer = Timer(pausedDisconnect, _releaseLink);
    } else if (state == AppLifecycleState.resumed) {
      _armIdleRelease();
    }
  }

  void _beginWrite() {
    _busy++;
    _releaseTimer?.cancel();
  }

  void _endWrite() {
    _busy--;
    if (_busy == 0) {
      if (_releaseWhenIdle) {
        _releaseLink();
      } else {
        _armIdleRelease();
      }
    }
  }
}

class _PrinterLifecycle with WidgetsBindingObserver {
  _PrinterLifecycle(this._source);

  final _PrinterLinkKeeper _source;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _source.handleLifecycle(state);
}
