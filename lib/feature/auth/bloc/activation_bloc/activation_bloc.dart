import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/local/hive_service_impl.dart';
import '../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../core/http/either.dart';
import '../../data_source/auth_data_source.dart';
import '../../models/activation_model.dart';
import '../../models/device_info_model.dart';
import 'activation_event.dart';

class ActivationBloc extends Bloc<ActivationEvent, BaseState<ActivationModel>> {
  final AuthDataSource _dataSource;
  final DeviceInfoModel _deviceInfo = DeviceInfoModel();

  final key1Controller = TextEditingController();
  final key2Controller = TextEditingController();
  final key3Controller = TextEditingController();
  final key4Controller = TextEditingController();

  final focusNode1 = FocusNode();
  final focusNode2 = FocusNode();
  final focusNode3 = FocusNode();
  final focusNode4 = FocusNode();

  ActivationBloc({
    required AuthDataSource dataSource,
  })  : _dataSource = dataSource,
        super(const BaseState()) {
    on<CheckActivationCode>(_onCheck);
    on<CheckDeviceActivation>(_onCheckDevice);
  }

  Future<void> initDevice(BuildContext context) async {
    await _deviceInfo.init(context);
  }

  // ============================================================
  // Activation Code
  // ============================================================

  Future<void> _onCheck(
      CheckActivationCode event,
      Emitter<BaseState<ActivationModel>> emit,
      ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getDeviceConfig(
      key1: event.key1,
      key2: event.key2,
      key3: event.key3,
      key4: event.key4,
      deviceCode: _deviceInfo.deviceCode ?? '',
      deviceWifiMAC: _deviceInfo.wifiMacAddress ?? '',
      deviceModel: _deviceInfo.deviceModel ?? '',
      deviceName: _deviceInfo.deviceName ?? '',
    );

    if (result.isError) {
      final failure = result.throwError();

      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: failure.message,
        ),
      );

      return;
    }

    final config = result.getOrThrow();

    // ============================================================
    // BaseURL القادم من API
    // ============================================================

    _debugLog('');
    _debugLog('════════════════════════════════════════════');
    _debugLog('[Activation] API Response');
    _debugLog('[Activation] BaseURL from API:');
    _debugLog(
      config.baseUrl.isNotEmpty ? config.baseUrl : 'NULL / EMPTY',
    );
    _debugLog('════════════════════════════════════════════');

    final activationCode =
        '${event.key1}-${event.key2}-${event.key3}-${event.key4}';

    // ============================================================
    // Save Activation + App Config
    // ============================================================

    await _saveConfig(
      config: config,
      activationCode: activationCode,
    );

    emit(
      state.copyWith(
        status: Status.success,
        items: [config],
      ),
    );
  }

  // ============================================================
  // Check Device Activation
  // ============================================================

  Future<void> _onCheckDevice(
      CheckDeviceActivation event,
      Emitter<BaseState<ActivationModel>> emit,
      ) async {
    final hive = HiveServiceImpl.instance;

    final activationCode = hive.getActivationCode() ?? '';

    if (activationCode.isEmpty) {
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: 'no_activation_code',
        ),
      );

      return;
    }

    // ============================================================
    // قراءة BaseURL من Hive
    // ============================================================

    final savedBaseUrl = hive.getBaseUrl();

    _debugLog('');
    _debugLog('════════════════════════════════════════════');
    _debugLog('[Activation] Check Device');
    _debugLog('[Activation] Activation Code: $activationCode');
    _debugLog('[Activation] BaseURL from Hive:');
    _debugLog(
      savedBaseUrl != null && savedBaseUrl.trim().isNotEmpty
          ? savedBaseUrl
          : 'NULL / EMPTY',
    );
    _debugLog('[Activation] Full App Config:');
    _debugLog(hive.getAppConfig().toString());
    _debugLog('════════════════════════════════════════════');

    emit(
      state.copyWith(
        status: Status.loading,
      ),
    );

    final result = await _dataSource.checkDeviceActivation(
      activationCode: activationCode,
      deviceCode: _deviceInfo.deviceCode ?? '',
      deviceWifiMAC: _deviceInfo.wifiMacAddress ?? '',
      deviceModel: _deviceInfo.deviceModel ?? '',
      deviceName: _deviceInfo.deviceName ?? '',
    );

    // SEC-012: the failure path awaits _clearConfig() BEFORE emitting, inside
    // the handler (a fold with an un-awaited async callback emitted after the
    // handler had completed, which bloc rejects).
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      if (failure.message == 'device_deactivated') {
        await _clearConfig();
      }
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }
    result.fold(
          (_) {},
          (_) {
        _debugLog(
          '[Activation] Device activation check succeeded',
        );

        emit(
          state.copyWith(
            status: Status.success,
            metadata: {
              'isActive': true,
            },
          ),
        );
      },
    );
  }

  // ============================================================
  // Save Activation Config
  // ============================================================

  Future<void> _saveConfig({
    required ActivationModel config,
    required String activationCode,
  }) async {
    final hive = HiveServiceImpl.instance;

    final json = config.toJson();

    // ============================================================
    // Before Hive Save
    // ============================================================

    _debugLog('');
    _debugLog('════════════════════════════════════════════');
    _debugLog('[Activation] Before Hive Save');

    _debugLog('[Activation] Activation Code:');
    _debugLog(activationCode);

    _debugLog('[Activation] BaseURL from API:');
    _debugLog(
      config.baseUrl.isNotEmpty ? config.baseUrl : 'NULL / EMPTY',
    );

    _debugLog('[Activation] App Config to Save:');
    _debugLog(json.toString());

    _debugLog('════════════════════════════════════════════');

    // ============================================================
    // Save Activation Code
    // ============================================================

    await hive.saveActivationCode(
      activationCode,
    );

    // ============================================================
    // Save Full App Config
    // ============================================================

    await hive.saveAppConfig(
      json,
    );

    // ============================================================
    // Read Again From Hive
    // ============================================================

    final savedActivationCode =
    hive.getActivationCode();

    final savedConfig =
    hive.getAppConfig();

    final savedBaseUrl =
    hive.getBaseUrl();

    // ============================================================
    // After Hive Save
    // ============================================================

    _debugLog('');
    _debugLog('════════════════════════════════════════════');
    _debugLog('[Activation] After Hive Save');

    _debugLog('[Activation] Activation Code from Hive:');
    _debugLog(
      savedActivationCode ?? 'NULL',
    );

    _debugLog('[Activation] BaseURL from API:');
    _debugLog(
      config.baseUrl.isNotEmpty ? config.baseUrl : 'NULL / EMPTY',
    );

    _debugLog('[Activation] BaseURL from Hive:');
    _debugLog(
      savedBaseUrl != null && savedBaseUrl.trim().isNotEmpty
          ? savedBaseUrl
          : 'NULL / EMPTY',
    );

    _debugLog('[Activation] Full App Config from Hive:');
    _debugLog(
      savedConfig?.toString() ?? 'NULL',
    );

    _debugLog('════════════════════════════════════════════');
    _debugLog('');
  }

  // ============================================================
  // Clear Activation Config
  // ============================================================

  Future<void> _clearConfig() async {
    final hive = HiveServiceImpl.instance;

    // SEC-013: a deactivated device also drops the user session (token, user,
    // basket, lookup cache), not only the activation config.
    await hive.clearSession();
    await hive.clearAppConfig();

    final baseUrlAfterClear =
    hive.getBaseUrl();

    final activationCodeAfterClear =
    hive.getActivationCode();

    _debugLog('');
    _debugLog('════════════════════════════════════════════');
    _debugLog('[Activation] App Config Cleared');
    _debugLog(
      '[Activation] Activation Code after clear: '
          '${activationCodeAfterClear ?? 'NULL'}',
    );
    _debugLog(
      '[Activation] BaseURL after clear: '
          '${baseUrlAfterClear ?? 'NULL'}',
    );
    _debugLog('════════════════════════════════════════════');
    _debugLog('');
  }

  // ============================================================
  // Move To Next Field
  // ============================================================

  void moveToNextField(
      String value,
      FocusNode current,
      FocusNode? next,
      ) {
    if (value.length == 4) {
      next != null
          ? next.requestFocus()
          : current.unfocus();
    }
  }

  // ============================================================
  // Paste Full Activation Code
  // ============================================================

  void pasteFullCode(String value) {
    if (!value.contains('-')) return;

    final parts = value.split('-');

    if (parts.isNotEmpty) {
      key1Controller.text = parts[0];
    }

    if (parts.length > 1) {
      key2Controller.text = parts[1];
    }

    if (parts.length > 2) {
      key3Controller.text = parts[2];
    }

    if (parts.length > 3) {
      key4Controller.text = parts[3];
    }

    if (parts.length >= 4) {
      focusNode4.unfocus();
    } else if (parts.length == 3) {
      focusNode4.requestFocus();
    } else if (parts.length == 2) {
      focusNode3.requestFocus();
    } else {
      focusNode2.requestFocus();
    }
  }

  // ============================================================
  // Dispose
  // ============================================================

  @override
  Future<void> close() {
    key1Controller.dispose();
    key2Controller.dispose();
    key3Controller.dispose();
    key4Controller.dispose();

    focusNode1.dispose();
    focusNode2.dispose();
    focusNode3.dispose();
    focusNode4.dispose();

    return super.close();
  }
}

/// SEC-004: activation/config diagnostics only in debug builds (debugPrint
/// is not stripped from release builds and would leak codes/config to logcat).
void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
