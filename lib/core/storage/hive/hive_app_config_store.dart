part of 'hive_service_impl.dart';

mixin _HiveAppConfigStore {
  static const String _activationCodeKey = 'activation_code';
  static const String _appConfigKey = 'app_config';

  Future<void> saveActivationCode(String code) async {
    await _HiveBoxes.settings?.put(_activationCodeKey, code);
    await _HiveBoxes.settings?.flush();
  }

  Future<void> clearActivationCode() async {
    await _HiveBoxes.settings?.delete(_activationCodeKey);
    await _HiveBoxes.settings?.flush();
    logger('[Hive] Activation code cleared');
  }

  String? getActivationCode() {
    final value = _HiveBoxes.settings?.get(_activationCodeKey);
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  Future<void> saveAppConfig(Map<String, dynamic> config) async {
    await _HiveBoxes.settings?.put(_appConfigKey, config);
    await _HiveBoxes.settings?.flush();
  }

  Map<String, dynamic>? getAppConfig() {
    final data = _HiveBoxes.settings?.get(_appConfigKey);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  Future<void> clearAppConfig() async {
    final settings = _HiveBoxes.settings;
    await settings?.delete(_activationCodeKey);
    await settings?.delete(_appConfigKey);
    await settings?.delete(_HiveSession.loggedInUserKey);
    await settings?.delete(_HiveSession.userIdKey);
    await settings?.delete(_HiveSession.sellerNameKey);
    await settings?.delete(_HiveSession.haveDiscountKey);
    await settings?.delete(_HiveSession.jwtTokenKey);
    _HiveSession.memory.clear();
  }

  String? _configValue(String key) => getAppConfig()?[key] as String?;

  String? getPrivateKey() => _configValue('PrivateKey');

  String? getPublicKey() => _configValue('PublicKey');

  String? getAuthorization() => _configValue('Authorization');

  String? getBaseUrl() => _configValue('BaseURL');

  String? getIpAddress() => _configValue('Server');

  String? getServerUserName() => _configValue('UserName');

  String? getServerPassword() => _configValue('PassWord');

  String? getDatabaseName() => _configValue('DBDescription');
}
