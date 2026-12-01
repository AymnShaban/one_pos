import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

EventTransformer<E> restartable<E>() =>
    (events, mapper) => _switchMap(events, mapper);

typedef DebounceTimerFactory =
    Timer Function(Duration duration, void Function() callback);

EventTransformer<E> debounceRestartable<E>(
  Duration duration, {
  DebounceTimerFactory timer = Timer.new,
}) =>
    (events, mapper) => _switchMap(_debounce(events, duration, timer), mapper);

Stream<T> _switchMap<E, T>(Stream<E> events, Stream<T> Function(E) mapper) {
  late StreamController<T> controller;
  StreamSubscription<E>? outer;
  StreamSubscription<T>? inner;
  var outerDone = false;

  void closeIfDone() {
    if (outerDone && inner == null && !controller.isClosed) controller.close();
  }

  controller = StreamController<T>(
    sync: true,
    onListen: () {
      outer = events.listen(
        (event) {
          final previous = inner;
          inner = null;
          previous?.cancel();
          late StreamSubscription<T> sub;
          sub = mapper(event).listen(
            controller.add,
            onError: controller.addError,
            onDone: () {
              if (identical(inner, sub)) inner = null;
              closeIfDone();
            },
          );
          inner = sub;
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          closeIfDone();
        },
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return controller.stream;
}

Stream<E> _debounce<E>(
  Stream<E> events,
  Duration duration,
  DebounceTimerFactory createTimer,
) {
  late StreamController<E> controller;
  StreamSubscription<E>? sub;
  Timer? timer;
  E? pending;
  var hasPending = false;

  void flush() {
    if (hasPending) {
      hasPending = false;
      controller.add(pending as E);
    }
  }

  controller = StreamController<E>(
    sync: true,
    onListen: () {
      sub = events.listen(
        (e) {
          pending = e;
          hasPending = true;
          timer?.cancel();
          timer = createTimer(duration, flush);
        },
        onError: controller.addError,
        onDone: () {
          timer?.cancel();
          flush();
          controller.close();
        },
      );
    },
    onCancel: () async {
      timer?.cancel();
      await sub?.cancel();
    },
  );
  return controller.stream;
}
