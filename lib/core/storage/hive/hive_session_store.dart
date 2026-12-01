part of 'hive_service_impl.dart';

abstract final class _HiveSession {
  static bool persist = true;
  static final Map<String, Object?> memory = {};

  static const String userModelKey = '__user_model';
  static const String loggedInUserKey = 'logged_in_user';
  static const String userIdKey = 'user_id';
  static const String sellerNameKey = 'seller_name';
  static const String haveDiscountKey = 'have_discount';
  static const String jwtTokenKey = 'jwt_token';

  static const List<String> settingsKeys = [
    jwtTokenKey,
    loggedInUserKey,
    userIdKey,
    sellerNameKey,
    haveDiscountKey,
  ];

  static void reset() {
    persist = true;
    memory.clear();
  }
}

mixin _HiveSessionStore {
  Future<void> clearUserModel();

  Future<void> clearBasket();

  bool get isSessionPersistent => _HiveSession.persist;

  Future<void> setSessionPersistence(bool persist) async {
    _HiveSession.persist = persist;
    _HiveSession.memory.clear();
    if (!persist) {
      await _HiveBoxes.user?.delete(HiveServiceImpl.currentUserKey);
      for (final key in _HiveSession.settingsKeys) {
        await _HiveBoxes.settings?.delete(key);
      }
      await _HiveBoxes.settings?.flush();
    }
  }

  Future<void> clearSession() async {
    await clearJwtToken();
    await clearUserModel();
    await _deleteSessionValue(_HiveSession.loggedInUserKey);
    await _deleteSessionValue(_HiveSession.userIdKey);
    await _deleteSessionValue(_HiveSession.sellerNameKey);
    await _deleteSessionValue(_HiveSession.haveDiscountKey);
    _HiveSession.memory.clear();
    await clearBasket();
    await _HiveBoxes.order?.delete(_currentOrderIdKey);
    await _HiveBoxes.settings?.flush();
  }

  Future<void> _putSessionValue(
    String key,
    Object? value, {
    bool flush = false,
  }) async {
    if (!_HiveSession.persist) {
      _HiveSession.memory[key] = value;
      return;
    }
    await _HiveBoxes.settings?.put(key, value);
    if (flush) await _HiveBoxes.settings?.flush();
  }

  dynamic _getSessionValue(String key) => _HiveSession.persist
      ? _HiveBoxes.settings?.get(key)
      : _HiveSession.memory[key];

  Future<void> _deleteSessionValue(String key) async {
    _HiveSession.memory.remove(key);
    await _HiveBoxes.settings?.delete(key);
  }

  Future<void> saveJwtToken(String token) async {
    LookupCache.instance.clear();
    await _putSessionValue(_HiveSession.jwtTokenKey, token, flush: true);
  }

  String? getJwtToken() {
    final value = _getSessionValue(_HiveSession.jwtTokenKey);
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  Future<void> clearJwtToken() async {
    LookupCache.instance.clear();
    await _deleteSessionValue(_HiveSession.jwtTokenKey);
  }

  Future<void> saveLoggedInUser(Map<String, dynamic> user) async =>
      await _putSessionValue(_HiveSession.loggedInUserKey, user);

  Map<String, dynamic>? getLoggedInUser() {
    final data = _getSessionValue(_HiveSession.loggedInUserKey);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  Future<void> saveUserId(int id) async {
    await _putSessionValue(_HiveSession.userIdKey, id, flush: true);
  }

  int? getUserId() => _getSessionValue(_HiveSession.userIdKey);

  Future<void> saveSellerName(String name) async =>
      await _putSessionValue(_HiveSession.sellerNameKey, name);

  String? getSellerName() => _getSessionValue(_HiveSession.sellerNameKey);

  Future<void> saveHaveDiscount(int value) async =>
      await _putSessionValue(_HiveSession.haveDiscountKey, value);

  int getHaveDiscount() => _getSessionValue(_HiveSession.haveDiscountKey) ?? 1;
}
