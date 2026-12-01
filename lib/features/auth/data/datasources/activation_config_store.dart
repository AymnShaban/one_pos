import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../../../../core/storage/hive/hive_service_impl.dart';
import '../models/activation_model.dart';

class ActivationConfigStore {
  const ActivationConfigStore();

  static const _rule = '════════════════════════════════════════════';

  HiveServiceImpl get _hive => HiveServiceImpl.instance;

  String get activationCode => _hive.getActivationCode() ?? '';

  void logApiResponse(ActivationModel config) {
    _log('');
    _log(_rule);
    _log('[Activation] API Response');
    _log('[Activation] BaseURL from API:');
    _log(_orEmpty(config.baseUrl));
    _log(_rule);
  }

  void logDeviceCheck(String activationCode) {
    _log('');
    _log(_rule);
    _log('[Activation] Check Device');
    _log('[Activation] Activation Code: $activationCode');
    _log('[Activation] BaseURL from Hive:');
    _log(_orEmpty(_hive.getBaseUrl()));
    _log('[Activation] Full App Config:');
    _log(_hive.getAppConfig().toString());
    _log(_rule);
  }

  void logDeviceCheckSucceeded() =>
      _log('[Activation] Device activation check succeeded');

  Future<void> save({
    required ActivationModel config,
    required String activationCode,
  }) async {
    final json = config.toJson();

    _log('');
    _log(_rule);
    _log('[Activation] Before Hive Save');
    _log('[Activation] Activation Code:');
    _log(activationCode);
    _log('[Activation] BaseURL from API:');
    _log(_orEmpty(config.baseUrl));
    _log('[Activation] App Config to Save:');
    _log(json.toString());
    _log(_rule);

    await _hive.saveActivationCode(activationCode);
    await _hive.saveAppConfig(json);

    _log('');
    _log(_rule);
    _log('[Activation] After Hive Save');
    _log('[Activation] Activation Code from Hive:');
    _log(_hive.getActivationCode() ?? 'NULL');
    _log('[Activation] BaseURL from API:');
    _log(_orEmpty(config.baseUrl));
    _log('[Activation] BaseURL from Hive:');
    _log(_orEmpty(_hive.getBaseUrl()));
    _log('[Activation] Full App Config from Hive:');
    _log(_hive.getAppConfig()?.toString() ?? 'NULL');
    _log(_rule);
    _log('');
  }

  Future<void> clear() async {
    await _hive.clearSession();
    await _hive.clearAppConfig();

    _log('');
    _log(_rule);
    _log('[Activation] App Config Cleared');
    _log(
      '[Activation] Activation Code after clear: '
      '${_hive.getActivationCode() ?? 'NULL'}',
    );
    _log('[Activation] BaseURL after clear: ${_hive.getBaseUrl() ?? 'NULL'}');
    _log(_rule);
    _log('');
  }

  static String _orEmpty(String? value) =>
      value != null && value.trim().isNotEmpty ? value : 'NULL / EMPTY';

  static void _log(String message) {
    if (kDebugMode) debugPrint(message);
  }
}
