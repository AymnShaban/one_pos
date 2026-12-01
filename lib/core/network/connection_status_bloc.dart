import 'dart:async';

import '../bloc/event_transformers.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

sealed class ConnectionStatusEvent {
  const ConnectionStatusEvent();
}

final class ConnectionStatusChanged extends ConnectionStatusEvent {
  const ConnectionStatusChanged(this.results);

  final List<ConnectivityResult> results;
}

final class ConnectionStatusRequested extends ConnectionStatusEvent {
  const ConnectionStatusRequested();
}

class ConnectionStatusBloc extends Bloc<ConnectionStatusEvent, bool> {
  ConnectionStatusBloc({
    Stream<List<ConnectivityResult>>? changes,
    Future<List<ConnectivityResult>> Function()? current,
    Future<bool> Function()? probe,
  }) : _current = current ?? Connectivity().checkConnectivity,
       _probe = probe ?? (() => InternetConnection().hasInternetAccess),
       super(true) {
    on<ConnectionStatusEvent>(_onEvent, transformer: restartable());
    _sub = (changes ?? Connectivity().onConnectivityChanged).listen(
      (r) => add(ConnectionStatusChanged(r)),
    );
    add(const ConnectionStatusRequested());
  }

  final Future<List<ConnectivityResult>> Function() _current;
  final Future<bool> Function() _probe;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  static bool hasInterface(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);

  Future<void> _onEvent(ConnectionStatusEvent event, Emitter<bool> emit) async {
    try {
      final results = switch (event) {
        ConnectionStatusChanged(:final results) => results,
        ConnectionStatusRequested() => await _current(),
      };
      if (!hasInterface(results)) {
        emit(false);
        return;
      }
      emit(await _probe());
    } catch (_) {
      emit(true);
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
