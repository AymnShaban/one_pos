import 'package:one_pos/core/widgets/data/time_picker_helper.dart';

import '../utils/helper.dart';

class ConnectivityService {
  ConnectivityService._() {
    _init();
  }

  static final ConnectivityService instance = ConnectivityService._();

  final _controller = StreamController<bool>.broadcast();
  bool _wasPreviouslyOffline = true;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Stream<bool> get onConnectivityChanged => _controller.stream;

  void _init() async {
    final hasInitialInternet = await InternetConnection().hasInternetAccess;
    _wasPreviouslyOffline = !hasInitialInternet;

    _subscription = Connectivity().onConnectivityChanged.listen((result) async {
      final hasInternet = await InternetConnection().hasInternetAccess;

      if (hasInternet && _wasPreviouslyOffline) {
        TimerHelper.throttle(() {
          _controller.add(true);
        });
      }

      _wasPreviouslyOffline = !hasInternet;
    });
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    TimerHelper.dispose();
    await _controller.close();
  }
}
