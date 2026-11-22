part of '../../settings_imports.dart';

class SettingsBloc extends Bloc<SettingsEvent, BaseState<UserSettingsModel>> {
  final HiveServiceImpl _hiveService;
  final AuthDataSource _authDataSource; // ✅ أضفنا هذا

  SettingsBloc({
    required HiveServiceImpl hiveService,
    required AuthDataSource authDataSource, // ✅ أضفنا هذا في constructor
  }) : _hiveService = hiveService,
       _authDataSource = authDataSource, // ✅ أضفنا هذا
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
      // Read the typed UserModel that login persisted via cacheUserModel().
      // Everything below is sourced from that record + real package metadata —
      // no hard-coded values.
      final user = _hiveService.getUserModel();

      // Real app version/build from the platform (package_info_plus). On any
      // failure (e.g. a test host without the channel) fall back to empty
      // rather than a fabricated value.
      String appVersion = '';
      String buildNumber = '';
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = info.version;
        buildNumber = info.buildNumber;
      } catch (_) {
        /* leave empty — never fake */
      }

      final model = UserSettingsModel.fromSession(
        user: user,
        lastLogin: _lastLoginFromToken(user?.token ?? ''),
        appVersion: appVersion,
        buildNumber: buildNumber,
      );
      emit(state.copyWith(status: Status.success, items: [model]));
    } catch (e) {
      emit(state.copyWith(status: Status.failure, errorMessage: e.toString()));
    }
  }

  /// Decodes the JWT's middle segment, reads `iat` (issued-at, seconds since
  /// epoch) and returns a short formatted string. Falls back to empty on any
  /// parse error — the UI just shows a blank line.
  String _lastLoginFromToken(String token) {
    if (token.isEmpty) return '';
    try {
      final parts = token.split('.');
      if (parts.length != 3) return '';
      var payload = parts[1];
      // base64Url requires '=' padding to a multiple of 4.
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

  void _onLogout(
    LogoutRequested event,
    Emitter<BaseState<UserSettingsModel>> emit,
  ) async {
    // Phase-02 (D-02): delegate to the single centralized logout — it clears
    // the token, user, and user-scoped cache, resets PermissionService to
    // guest, and replaces the navigation stack with Login.
    if (getIt.isRegistered<SessionManager>()) {
      await getIt<SessionManager>().logout();
    }
    emit(state.copyWith(status: Status.success));
  }

  // ✅ الدالة المطورة مع deactivateDevice
  void _onResetActivation(
    ResetActivationRequested event,
    Emitter<BaseState<UserSettingsModel>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    try {
      // 1️⃣ جلب كود التفعيل من Hive
      final activationCode = _hiveService.getActivationCode();
      _debugLog('[Settings] Activation code found: $activationCode');

      // 2️⃣ لو في كود تفعيل، نطلبه من السيرفر
      if (activationCode != null && activationCode.isNotEmpty) {
        _debugLog('[Settings] Calling deactivateDevice for: $activationCode');

        final result = await _authDataSource.deactivateDevice(
          activationCode: activationCode,
        );

        if (result.isError) {
          // لو السيرفر رجع error، نعرض رسالة للمستخدم
          _debugLog(
            '[Settings] Deactivation failed: ${result.throwError().message}',
          );
          emit(
            state.copyWith(
              status: Status.failure,
              errorMessage: 'settings.deactivation_failed'.tr(),
              // UI-009: the screen shows the error only for this action.
              metadata: {'action': 'reset_activation_failed'},
            ),
          );
          return;
        }

        // لو نجحنا، نطبع log للتأكيد
        _debugLog(
          '[Settings] Device deactivated successfully: $activationCode',
        );
      } else {
        // لو مفيش كود تفعيل، نكمل عادي
        _debugLog('[Settings] No activation code found to deactivate');
      }

      // 3️⃣ مسح كل البيانات المحلية
      await _hiveService.clearActivationCode();
      await _hiveService.clearAppConfig();
      await _hiveService.clearJwtToken();
      await _hiveService.clearUserModel();
      await _hiveService.clearBasket(); // اختياري: مسح السلة

      // Phase-01 RBAC: reset permissions to guest after wiping the user.
      if (getIt.isRegistered<PermissionService>()) {
        getIt<PermissionService>().refresh();
      }

      _debugLog('[Settings] All local data cleared successfully');

      // 4️⃣ إرسال تحديث الحالة مع metadata
      emit(
        state.copyWith(
          status: Status.success,
          metadata: {'action': 'reset_activation'},
        ),
      );
    } catch (e) {
      // 5️⃣ أي خطأ غير متوقع
      _debugLog('[Settings] Reset activation error: $e');
      emit(state.copyWith(status: Status.failure, errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    // تنظيف الموارد لو محتاج
    return super.close();
  }
}

/// SEC-004: activation/config diagnostics only in debug builds (debugPrint
/// is not stripped from release builds and would leak codes/config to logcat).
void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
