import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/http/either.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/core/local/hive_service_impl.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/session/session_manager.dart';
import 'package:one_pos/feature/auth/data_source/auth_data_source.dart';
import 'package:one_pos/feature/auth/models/activation_model.dart';
import 'package:one_pos/feature/main/settings/settings_imports.dart';

/// Auth data source fake — none of its methods are reached by the logout or
/// (no-activation-code) reset paths exercised here.
class _FakeAuth implements AuthDataSource {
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
  }) => throw UnimplementedError();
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
          sessionCleared = true; // only the centralized logout clears here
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

    // Reset emitted its own action…
    expect(actions.contains('reset_activation'), isTrue);
    // …and never went through the logout/session-clear path.
    expect(sessionCleared, isFalse);

    await sub.cancel();
  });
}
