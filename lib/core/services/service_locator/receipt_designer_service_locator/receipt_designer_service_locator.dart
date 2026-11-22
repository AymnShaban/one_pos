part of '../services_imports.dart';

/// DI for the Receipt Designer: the company-isolated template store and the
/// editor cubit. The store is backed by a dedicated Hive box ([openBox]) opened
/// once at startup, and keyed by the device activation code so one installation
/// serving different companies never shares a receipt design between them.
class ReceiptDesignerServiceLocator {
  ReceiptDesignerServiceLocator._();

  // Single shared Hive-backed key/value store (opened in [openBox]).
  static final HiveKeyValueStore _kvStore = HiveKeyValueStore();

  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<KeyValueStore>(() => _kvStore);

    getIt.registerLazySingleton<ReceiptTemplateStore>(
      () => ReceiptTemplateStore(
        kv: getIt<KeyValueStore>(),
        // Per-company isolation: the activation code is the tenant id. Empty
        // (not yet activated) falls back to a 'default' namespace inside the
        // store, so persistence still works before activation.
        companyKey: () => HiveServiceImpl.instance.getActivationCode() ?? '',
      ),
    );

    getIt.registerFactory<ReceiptDesignerCubit>(
      () => ReceiptDesignerCubit(getIt<ReceiptTemplateStore>()),
    );
  }

  /// Opens the Hive box backing the store. MUST run after
  /// [HiveServiceImpl.init] (which calls `Hive.initFlutter`). Idempotent and
  /// crash-proof: a corrupt box is recreated empty (see [HiveKeyValueStore]).
  static Future<void> openBox() => _kvStore.open();
}
