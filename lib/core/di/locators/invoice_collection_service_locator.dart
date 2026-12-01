part of '../services_imports.dart';

class InvoiceCollectionServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<InvoiceCollectionDataSource>(
      () => InvoiceCollectionDataSourceImpl(getIt<GenericDataSource>()),
    );

    getIt.registerFactory<InvoiceCollectionBloc>(
      () => InvoiceCollectionBloc(
        dataSource: getIt<InvoiceCollectionDataSource>(),
      ),
    );

    getIt.registerFactory<InvoiceSearchBloc>(
      () => InvoiceSearchBloc(dataSource: getIt<InvoiceCollectionDataSource>()),
    );
  }
}
