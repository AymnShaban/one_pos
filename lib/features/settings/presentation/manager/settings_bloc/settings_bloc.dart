part of '../../../settings_imports.dart';

class SettingsBloc extends Bloc<SettingsEvent, BaseState<UserSettingsModel>> {
  final HiveServiceImpl _hiveService;
  final AuthDataSource _authDataSource;

  SettingsBloc({
    required HiveServiceImpl hiveService,
    required AuthDataSource authDataSource,
  }) : _hiveService = hiveService,
       _authDataSource = authDataSource,
       super(const BaseState()) {
    on<LoadSettings>(_onLoad);
    on<LogoutRequested>(_onLogout);
    on<ResetActivationRequested>(_onResetActivation);
  }

  Future<void> _onLoad(
    LoadSettings event,
    Emitter<BaseState<UserSettingsModel>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));
    try {
      final user = _hiveService.getUserModel();

      String appVersion = '';
      String buildNumber = '';
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = info.version;
        buildNumber = info.buildNumber;
      } catch (_) {}

      final model = UserSettingsModel.fromSession(
        user: user,
        lastLogin: _lastLoginFromToken(user?.token ?? ''),
        appVersion: appVersion,
        buildNumber: buildNumber,
      );
      emit(state.copyWith(status: Status.success, items: [model]));
    } catch (_) {
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: 'settings.load_error',
        ),
      );
    }
  }

  String _lastLoginFromToken(String token) {
    if (token.isEmpty) return '';
    try {
      final parts = token.split('.');
      if (parts.length != 3) return '';
      var payload = parts[1];
      payload += '=' * ((4 - payload.length % 4) % 4);
      final json = utf8.decode(base64Url.decode(payload));
      final map = jsonDecode(json) as Map<String, dynamic>;
      final iat = map['iat'];
      if (iat is! int) return '';
      final dt = DateTime.fromMillisecondsSinceEpoch(iat * 1000).toLocal();
      String two(int v) => v.toString().padLeft(2, '0');
      return '${dt.year}/${two(dt.month)}/${two(dt.day)}  '
          '${two(dt.hour)}:${two(dt.minute)}';
    } catch (_) {
      return '';
    }
  }

  Future<void> _onLogout(
    LogoutRequested event,
    Emitter<BaseState<UserSettingsModel>> emit,
  ) async {
    if (getIt.isRegistered<SessionManager>()) {
      await getIt<SessionManager>().logout();
    }
    emit(state.copyWith(status: Status.success));
  }

  static const String resetInProgressAction = 'reset_activation_in_progress';
  static const String resetFailedAction = 'reset_activation_failed';
  static const String resetFailedMessageKey = 'settings.deactivation_failed';

  Future<void> _onResetActivation(
    ResetActivationRequested event,
    Emitter<BaseState<UserSettingsModel>> emit,
  ) async {
    if (state.metadata['action'] == resetInProgressAction) return;
    emit(
      state.copyWith(
        status: Status.loading,
        metadata: {'action': resetInProgressAction},
      ),
    );

    try {
      final activationCode = _hiveService.getActivationCode();
      _debugLog('[Settings] Activation code found: $activationCode');

      if (activationCode != null && activationCode.isNotEmpty) {
        _debugLog('[Settings] Calling deactivateDevice for: $activationCode');

        final result = await _authDataSource.deactivateDevice(
          activationCode: activationCode,
        );

        if (result.isError) {
          final reason = result.throwError().message;
          _debugLog('[Settings] Deactivation failed: $reason');
          emit(
            state.copyWith(
              status: Status.failure,
              errorMessage: reason == deactivationNetworkErrorKey
                  ? deactivationNetworkErrorKey
                  : resetFailedMessageKey,
              metadata: {'action': resetFailedAction},
            ),
          );
          return;
        }

        _debugLog(
          '[Settings] Device deactivated successfully: $activationCode',
        );
      } else {
        _debugLog('[Settings] No activation code found to deactivate');
      }

      await _hiveService.clearActivationCode();
      await _hiveService.clearAppConfig();
      await _hiveService.clearSession();

      if (getIt.isRegistered<PermissionService>()) {
        getIt<PermissionService>().refresh();
      }

      _debugLog('[Settings] All local data cleared successfully');

      emit(
        state.copyWith(
          status: Status.success,
          metadata: {'action': 'reset_activation'},
        ),
      );
    } catch (e) {
      _debugLog('[Settings] Reset activation error: ${e.runtimeType}');
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: resetFailedMessageKey,
          metadata: {'action': resetFailedAction},
        ),
      );
    }
  }
}

void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
