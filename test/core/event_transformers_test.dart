import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/bloc/event_transformers.dart';

// TEST-009: no wall-clock waits. Each simulated request is held open by a
// Completer the test releases in a chosen order, the debounce uses an
// injected timer fired by hand, and `pumpEventQueue` drains microtasks.

class _SearchBloc extends Bloc<String, String> {
  _SearchBloc(EventTransformer<String>? transformer, {this.onRequest})
    : super('') {
    on<String>((query, emit) async {
      onRequest?.call(query);
      await _gate(query).future;
      emit('result:$query');
    }, transformer: transformer);
  }

  final void Function(String)? onRequest;
  final _gates = <String, Completer<void>>{};

  Completer<void> _gate(String query) =>
      _gates.putIfAbsent(query, Completer<void>.new);

  /// Lets the in-flight request for [query] return its response.
  void respond(String query) => _gate(query).complete();
}

class _ManualTimer implements Timer {
  _ManualTimer(this._callback);

  final void Function() _callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

void main() {
  test(
    'WITHOUT a transformer the stale response wins (the original bug)',
    () async {
      final bloc = _SearchBloc(null);
      bloc
        ..add('old')
        ..add('new');
      await pumpEventQueue();
      bloc.respond('new');
      await pumpEventQueue();
      bloc.respond('old');
      await pumpEventQueue();
      expect(bloc.state, 'result:old');
      await bloc.close();
    },
  );

  test(
    'restartable: the latest request wins, the stale emit is dropped',
    () async {
      final states = <String>[];
      final bloc = _SearchBloc(restartable());
      final sub = bloc.stream.listen(states.add);
      bloc
        ..add('old')
        ..add('new');
      await pumpEventQueue();
      bloc.respond('new');
      await pumpEventQueue();
      bloc.respond('old');
      await pumpEventQueue();
      expect(bloc.state, 'result:new');
      expect(states, ['result:new']);
      await sub.cancel();
      await bloc.close();
    },
  );

  test('restartable: sequential events are all handled', () async {
    final bloc = _SearchBloc(restartable());
    bloc.add('a');
    await pumpEventQueue();
    bloc.respond('a');
    await pumpEventQueue();
    expect(bloc.state, 'result:a');
    bloc.add('b');
    await pumpEventQueue();
    bloc.respond('b');
    await pumpEventQueue();
    expect(bloc.state, 'result:b');
    await bloc.close();
  });

  test('debounceRestartable: a typing burst makes ONE request', () async {
    final timers = <_ManualTimer>[];
    final requests = <String>[];
    final bloc = _SearchBloc(
      debounceRestartable(
        const Duration(milliseconds: 50),
        timer: (_, callback) {
          final t = _ManualTimer(callback);
          timers.add(t);
          return t;
        },
      ),
      onRequest: requests.add,
    );
    for (final text in ['a', 'ab', 'abc']) {
      bloc.add(text);
      await pumpEventQueue();
    }
    expect(requests, isEmpty, reason: 'nothing is sent while typing');
    expect(timers.where((t) => t.isActive), hasLength(1));

    timers.last.fire();
    await pumpEventQueue();
    expect(requests, ['abc']);
    bloc.respond('abc');
    await pumpEventQueue();
    expect(bloc.state, 'result:abc');
    await bloc.close();
  });

  test('closing the bloc while a request is in flight is safe', () async {
    final bloc = _SearchBloc(restartable());
    bloc.add('x');
    await pumpEventQueue();
    await bloc.close();
    bloc.respond('x');
    await pumpEventQueue();
    expect(bloc.state, '');
  });
}
