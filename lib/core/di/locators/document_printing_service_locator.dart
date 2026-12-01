import 'package:get_it/get_it.dart';

import '../../../features/document_printing/document_printing_imports.dart';
import '../../../features/new_invoice/new_invoice_imports.dart'
    show PrinterDataSource;
import '../../../features/receipt_designer/data/datasources/receipt_template_store.dart';
import '../../storage/hive/hive_service_impl.dart';

class DocumentPrintingServiceLocator {
  DocumentPrintingServiceLocator._();

  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<DocumentPrintPrefs>(
      () => DocumentPrintPrefs(
        kv: getIt<KeyValueStore>(),
        companyKey: () => HiveServiceImpl.instance.getActivationCode() ?? '',
      ),
    );
    getIt.registerLazySingleton<DocumentOutputPort>(
      () => PrinterDocumentOutputPort(getIt<PrinterDataSource>()),
    );
    getIt.registerLazySingleton<BluetoothAccessGate>(
      () => const PluginBluetoothAccessGate(),
    );
    getIt.registerFactory<DocumentPrintBloc>(
      () => DocumentPrintBloc(
        port: getIt<DocumentOutputPort>(),
        prefs: getIt<DocumentPrintPrefs>(),
        access: getIt<BluetoothAccessGate>(),
      ),
    );
    getIt.registerFactory<DocumentPrintSettingsBloc>(
      () => DocumentPrintSettingsBloc(getIt<DocumentPrintPrefs>()),
    );
  }
}
