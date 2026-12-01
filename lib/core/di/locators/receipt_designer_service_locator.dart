part of '../services_imports.dart';

class ReceiptDesignerServiceLocator {
  ReceiptDesignerServiceLocator._();

  static final HiveKeyValueStore _kvStore = HiveKeyValueStore();

  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<KeyValueStore>(() => _kvStore);

    getIt.registerLazySingleton<ReceiptTemplateStore>(
      () => ReceiptTemplateStore(
        kv: getIt<KeyValueStore>(),
        companyKey: () => HiveServiceImpl.instance.getActivationCode() ?? '',
      ),
    );

    getIt.registerFactory<ReceiptDesignerBloc>(
      () => ReceiptDesignerBloc(getIt<ReceiptTemplateStore>()),
    );
  }

  static Future<void> openBox() async {
    await _kvStore.open();
    try {
      await GetIt.instance<ReceiptTemplateStore>().migrateLegacyDraft();
    } catch (e) {
      ReceiptLayoutLog.error('Legacy receipt draft migration failed: $e');
    }
    try {
      await GetIt.instance<ReceiptTemplateStore>().adoptLegacyLogo(
        ReceiptLogoStore().adopt,
      );
    } catch (e) {
      ReceiptLayoutLog.error('Receipt logo migration failed: $e');
    }
  }
}
