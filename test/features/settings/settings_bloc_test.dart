import 'dart:async';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/bloc/paginated_bloc/paginated_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/session/session_manager.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/auth/data/models/activation_model.dart';
import 'package:one_pos/features/settings/settings_imports.dart';

class _FakeAuth implements AuthDataSource {
  _FakeAuth({this.deactivate});

  final Future<Either<Failure, void>> Function()? deactivate;

  @override
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> checkDeviceActivation({
    required String activationCode,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) => deactivate != null ? deactivate!() : throw UnimplementedError();
}

void main() {
  late bool sessionCleared;
  late SettingsBloc bloc;

  setUp(() {
    sessionCleared = false;
    GetIt.I.registerSingleton<PermissionService>(
      PermissionService(userReader: () => null),
    );
    GetIt.I.registerSingleton<SessionManager>(
      SessionManager(
        clearStoredSession: () async {
          sessionCleared = true;
        },
        permissions: GetIt.I<PermissionService>(),
        navigateToLogin: () {},
      ),
    );
    bloc = SettingsBloc(
      hiveService: HiveServiceImpl.instance,
      authDataSource: _FakeAuth(),
    );
  });

  tearDown(() async {
    await bloc.close();
    await GetIt.I.reset();
  });

  test('logout routes through the centralized SessionManager', () async {
    bloc.add(const LogoutRequested());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(sessionCleared, isTrue);
  });

  test('device reset is a SEPARATE action and does NOT call logout', () async {
    final actions = <String?>[];
    final sub = bloc.stream.listen((s) => actions.add(s.metadata['action']));

    bloc.add(const ResetActivationRequested());
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(actions.contains('reset_activation'), isTrue);
    expect(sessionCleared, isFalse);

    await sub.cancel();
  });

  group('reset activation with a stored activation code', () {
    late Directory tmp;
    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('settings_reset');
      await HiveServiceImpl.initAt(tmp.path);
    });
    tearDownAll(() async {
      await Hive.close();
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    });

    Future<List<BaseState<UserSettingsModel>>> run(_FakeAuth auth) async {
      await HiveServiceImpl.instance.saveActivationCode('AAAA-BBBB-CCCC-DDDD');
      final b = SettingsBloc(
        hiveService: HiveServiceImpl.instance,
        authDataSource: auth,
      );
      final states = <BaseState<UserSettingsModel>>[];
      final settled = Completer<void>();
      final sub = b.stream.listen((s) {
        states.add(s);
        if (s.status != Status.loading && !settled.isCompleted) {
          settled.complete();
        }
      });
      b.add(const ResetActivationRequested());
      b.add(const ResetActivationRequested());
      await settled.future.timeout(const Duration(seconds: 10));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      await b.close();
      return states;
    }

    test('UI-009: a rejected deactivation reports a translatable failure '
        'and keeps the activation', () async {
      final states = await run(
        _FakeAuth(
          deactivate: () async =>
              Left(ServerFailure(message: 'deactivation_error')),
        ),
      );
      expect(
        states.first.metadata['action'],
        SettingsBloc.resetInProgressAction,
      );
      expect(states.last.status, Status.failure);
      expect(states.last.metadata['action'], SettingsBloc.resetFailedAction);
      expect(states.last.errorMessage, SettingsBloc.resetFailedMessageKey);
      expect(HiveServiceImpl.instance.getActivationCode(), isNotNull);
    });

    test(
      'UI-009: an unexpected error is reported, never left silent',
      () async {
        final states = await run(
          _FakeAuth(deactivate: () async => throw StateError('boom')),
        );
        expect(states.last.status, Status.failure);
        expect(states.last.metadata['action'], SettingsBloc.resetFailedAction);
        expect(states.last.errorMessage, isNot(contains('boom')));
      },
    );

    test(
      'a second tap while resetting does not send a second request',
      () async {
        var calls = 0;
        final completer = Completer<Either<Failure, void>>();
        final states = run(
          _FakeAuth(
            deactivate: () {
              calls++;
              return completer.future;
            },
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        completer.complete(const Right(null));
        final result = await states;
        expect(calls, 1);
        expect(result.last.metadata['action'], 'reset_activation');
        expect(HiveServiceImpl.instance.getActivationCode(), isNull);
      },
    );
  });
}
