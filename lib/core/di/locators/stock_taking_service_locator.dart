part of '../services_imports.dart';

class BarrenServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<StockDataSource>(
      () => StockDataSourceImpl(getIt<GenericDataSource>()),
    );

    getIt.registerFactory<StockBloc>(() => StockBloc(getIt<StockDataSource>()));

    getIt.registerFactory<StockItemsBloc>(
      () => StockItemsBloc(getIt<ProductSearchDataSource>()),
    );

    getIt.registerFactory<InvoiceBloc>(
      () => InvoiceBloc(
        searchDataSource: getIt<ProductSearchDataSource>(),
        invoiceCache: getIt<InvoiceCache>(),
      ),
    );
  }
}
