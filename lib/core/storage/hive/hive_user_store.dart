part of 'hive_service_impl.dart';

const String _currentOrderIdKey = 'current_order_id';

mixin _HiveUserStore implements IUserCache {
  @override
  Future<void> cacheUserModel(UserModel user) async {
    if (!_HiveSession.persist) {
      _HiveSession.memory[_HiveSession.userModelKey] = user;
      return;
    }
    await _HiveBoxes.user?.put(HiveServiceImpl.currentUserKey, user);
  }

  @override
  UserModel? getUserModel() {
    if (!_HiveSession.persist) {
      return _HiveSession.memory[_HiveSession.userModelKey] as UserModel?;
    }
    return _HiveBoxes.user?.get(HiveServiceImpl.currentUserKey);
  }

  @override
  Future<void> clearUserModel() async {
    _HiveSession.memory.remove(_HiveSession.userModelKey);
    await _HiveBoxes.user?.delete(HiveServiceImpl.currentUserKey);
  }

  @override
  Future updateCachedUserModel(UserModel user) async {
    await cacheUserModel(user);
    logger('Updated user in cache');
  }

  @override
  Map<String, dynamic>? getLocation() {
    final data = _HiveBoxes.location?.get(HiveServiceImpl.selectedLocationKey);
    return data?.cast<String, dynamic>();
  }

  @override
  Future<void> saveLocation({
    required String address,
    String? districtName,
    String? regionName,
    String? addressNotes,
    double? latitude,
    double? longitude,
  }) async {
    await _HiveBoxes.location?.put(HiveServiceImpl.selectedLocationKey, {
      'address': address,
      'districtName': districtName,
      'regionName': regionName,
      'addressNotes': addressNotes,
      'latitude': latitude,
      'longitude': longitude,
    });
    logger('Saved location to cache: $districtName, $regionName');
  }

  @override
  Future<void> saveProfileImage(String path) async {
    await _HiveBoxes.settings?.put(HiveServiceImpl.profileImageKey, path);
    logger('Saved profile image path to cache: $path');
  }

  @override
  String? getProfileImage() {
    return _HiveBoxes.settings?.get(HiveServiceImpl.profileImageKey);
  }

  @override
  Future<void> cacheOrderId(String orderId) async {
    await _HiveBoxes.order?.put(_currentOrderIdKey, orderId);
  }

  @override
  Future<void> upDateOrderId(String orderId) async {
    await _HiveBoxes.order?.put(_currentOrderIdKey, orderId);
  }

  @override
  String? getOrderId() {
    return _HiveBoxes.order?.get(_currentOrderIdKey);
  }

  Future<void> cacheDeliveryAddition(AreasModel area) async {
    await _HiveBoxes.selectedArea?.put(
      HiveServiceImpl.deliveryAdditionKey,
      area,
    );
    logger('Cached delivery addition area: ${area.districtName}');
  }

  AreasModel? getDeliveryAddition() {
    return _HiveBoxes.selectedArea?.get(HiveServiceImpl.deliveryAdditionKey);
  }

  Future<void> clearDeliveryAddition() async {
    await _HiveBoxes.selectedArea?.delete(HiveServiceImpl.deliveryAdditionKey);
  }
}
