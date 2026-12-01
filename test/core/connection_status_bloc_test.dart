import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/network/connection_status_bloc.dart';

void main() {
  late StreamController<List<ConnectivityResult>> changes;
  late bool reachable;
  late int probes;

  setUp(() {
    changes = StreamController<List<ConnectivityResult>>();
    reachable = true;
    probes = 0;
  });

  tearDown(() => changes.close());

  ConnectionStatusBloc build({
    List<ConnectivityResult> initial = const [ConnectivityResult.wifi],
  }) => ConnectionStatusBloc(
    changes: changes.stream,
    current: () async => initial,
    probe: () async {
      probes++;
      return reachable;
    },
  );

  Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));

  test('reports offline without probing when there is no interface', () async {
    final bloc = build(initial: const [ConnectivityResult.none]);
    await pump();
    expect(bloc.state, isFalse);
    expect(probes, 0);
    await bloc.close();
  });

  test('follows interface changes and verifies reachability', () async {
    final bloc = build();
    await pump();
    expect(bloc.state, isTrue);
    changes.add(const [ConnectivityResult.none]);
    await pump();
    expect(bloc.state, isFalse);
    reachable = false;
    changes.add(const [ConnectivityResult.mobile]);
    await pump();
    expect(bloc.state, isFalse);
    reachable = true;
    changes.add(const [ConnectivityResult.wifi]);
    await pump();
    expect(bloc.state, isTrue);
    await bloc.close();
  });

  test('a failing check does not falsely report offline', () async {
    final bloc = ConnectionStatusBloc(
      changes: changes.stream,
      current: () async => const [ConnectivityResult.wifi],
      probe: () async => throw StateError('probe failed'),
    );
    await pump();
    expect(bloc.state, isTrue);
    await bloc.close();
  });
}
