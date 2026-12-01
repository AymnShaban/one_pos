import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/sync_manager.dart';

void main() {
  test('one reconnect runs each callback exactly once, whatever the number '
      'of registered lists', () async {
    final net = StreamController<bool>.broadcast();
    var subscriptions = 0;
    final sm = SyncManager(
      connectivity: () {
        subscriptions++;
        return net.stream;
      },
    );
    final calls = [0, 0, 0];
    final cbs = [
      for (var i = 0; i < 3; i++)
        () async {
          calls[i]++;
        },
    ];
    cbs.forEach(sm.registerSyncCallback);
    expect(subscriptions, 1);

    net.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(calls, [1, 1, 1]);

    net.add(false);
    await Future<void>.delayed(Duration.zero);
    expect(calls, [1, 1, 1]);

    sm.unregisterSyncCallback(cbs[0]);
    net.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(calls, [1, 2, 2]);

    await sm.dispose();
    await net.close();
  });

  test('no connectivity source means no subscription (tests / boot)', () async {
    final sm = SyncManager();
    var ran = 0;
    sm.registerSyncCallback(() async => ran++);
    await sm.syncAll();
    expect(ran, 1);
  });
}
