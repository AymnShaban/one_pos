import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/auth/data/models/areas_model.dart';
import 'package:one_pos/features/stock_taking/data/models/invoice_product.dart';
import 'package:one_pos/features/basket/basket_imports.dart';
import 'package:one_pos/core/models/barren_invoice_model.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/logging/app_logger.dart';
import 'package:one_pos/core/models/item_model.dart';
import '../secure/secure_storage.dart';
import 'hive_encryption.dart';
part 'user_cache_interface.dart';
part 'paginated_cache_interface.dart';
part 'invoice_cache.dart';
part 'hive_boxes.dart';
part 'hive_session_store.dart';
part 'hive_user_store.dart';
part 'hive_app_config_store.dart';
part 'hive_basket_store.dart';
part 'hive_invoice_store.dart';

class HiveServiceImpl
    with
        _HiveSessionStore,
        _HiveUserStore,
        _HiveAppConfigStore,
        _HiveBasketStore,
        _HiveInvoiceStore
    implements IUserCache, IBasket, InvoiceCache {
  static const String userBoxName = 'user_box';
  static const String currentUserKey = 'current_user';
  static const String orderBoxName = 'order_box';
  static const String selectedAreaBoxName = 'selected_area_box';
  static const String locationBoxName = 'location_box';
  static const String selectedLocationKey = 'selected_location';
  static const String settingsBoxName = 'settings_box';
  static const String basketBoxName = 'basket_box';
  static const String invoiceBoxName = 'invoice_box';
  static const String currentInvoiceKey = 'current_invoice';
  static const String invoiceLinesBoxName = 'invoice_lines_box';
  static const String profileImageKey = 'profile_image';
  static const String deliveryAdditionKey = 'delivery_addition';

  HiveServiceImpl._();

  static final HiveServiceImpl instance = HiveServiceImpl._();

  static HiveEncryption? get encryption => _HiveBoxes.encryption;

  static Set<String> get openFailures => _HiveBoxes.openFailures;

  static Future<void> init({required SecureStorage secureStorage}) async {
    await Hive.initFlutter();
    await _HiveBoxes.openAll(secureStorage);
  }

  @visibleForTesting
  static Future<void> initAt(
    String path, {
    SecureStorage? secureStorage,
  }) async {
    Hive.init(path);
    await _HiveBoxes.openAll(
      secureStorage ??
          _HiveBoxes.testKeyStores.putIfAbsent(
            path,
            () => InMemorySecureStorage(),
          ),
    );
  }

  Future<void> _cachePage<T>(List<T> items, {String? cacheKey}) async {
    if (cacheKey == null) return;
    final box = await Hive.openBox<T>(cacheKey);
    await box.clear();
    await box.addAll(items);
  }

  Future<List<T>> _getCachedPage<T>({String? cacheKey}) async {
    if (cacheKey == null) return <T>[];
    final box = await Hive.openBox<T>(cacheKey);
    return box.values.toList();
  }
}
