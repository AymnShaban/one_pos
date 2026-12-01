import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/bloc/event_transformers.dart';

class _ManualTimer implements Timer {
  _ManualTimer(this.duration, this._callback);

  final Duration duration;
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

class _Clock {
  final timers = <_ManualTimer>[];

  Timer create(Duration duration, void Function() callback) {
    final t = _ManualTimer(duration, callback);
    timers.add(t);
    return t;
  }

  _ManualTimer get last => timers.last;
}

void main() {
  late _Clock clock;
  late StreamController<String> events;
  late List<String> handled;
  late StreamSubscription<String> sub;

  setUp(() {
    clock = _Clock();
    events = StreamController<String>();
    handled = [];
    final transformer = debounceRestartable<String>(
      const Duration(milliseconds: 300),
      timer: clock.create,
    );
    sub = transformer(
      events.stream,
      (e) => Stream<String>.value(e),
    ).listen(handled.add);
  });

  tearDown(() async {
    await sub.cancel();
    await events.close();
  });

  test('TEST-009: nothing runs before the debounce window ends', () async {
    events.add('a');
    await pumpEventQueue();
    expect(clock.last.duration, const Duration(milliseconds: 300));
    expect(clock.last.isActive, isTrue);
    expect(handled, isEmpty);
  });

  test(
    'TEST-009: each new event restarts the window; only the last runs',
    () async {
      events
        ..add('a')
        ..add('ab')
        ..add('abc');
      await pumpEventQueue();
      expect(clock.timers.length, 3);
      expect(clock.timers[0].isActive, isFalse);
      expect(clock.timers[1].isActive, isFalse);

      clock.timers[0].fire();
      clock.timers[1].fire();
      await pumpEventQueue();
      expect(handled, isEmpty);

      clock.last.fire();
      await pumpEventQueue();
      expect(handled, ['abc']);
    },
  );

  test('TEST-009: separate windows each run once', () async {
    events.add('x');
    await pumpEventQueue();
    clock.last.fire();
    await pumpEventQueue();
    events.add('y');
    await pumpEventQueue();
    clock.last.fire();
    await pumpEventQueue();
    expect(handled, ['x', 'y']);
  });

  test(
    'TEST-009: cancelling the subscription cancels the pending timer',
    () async {
      events.add('late');
      await pumpEventQueue();
      final pending = clock.last;
      await sub.cancel();
      expect(pending.isActive, isFalse);
      pending.fire();
      await pumpEventQueue();
      expect(handled, isEmpty);
    },
  );
}
