part of '../services_imports.dart';

/// DI for the AI assistant. Tools receive the app's EXISTING datasources from
/// get_it (same Dio, auth interceptor, base URL, error mapping) — never raw
/// HTTP. Nothing here touches Firebase: Genkit is created lazily by the
/// factory when the assistant screen first opens.
class AiAssistantServiceLocator {
  AiAssistantServiceLocator._();

  static Future<void> init({required GetIt getIt}) async {
    // Image picking + voice-note recording for the assistant composer.
    // Images / audio only ever go to the configured AI provider (Firebase AI
    // Logic), as inline data of the chat request.
    getIt.registerLazySingleton<AssistantMediaSource>(
      DeviceAssistantMediaSource.new,
    );

    getIt.registerLazySingleton<LocalCurrencyResolver>(
      () => LocalCurrencyResolver(getIt<ReportsLookupDataSource>()),
    );

    getIt.registerLazySingleton<AssistantSessionFactory>(
      () => AssistantSessionFactory(
        principal: () => AssistantSessionFactory.principalFrom(
          getIt<PermissionService>(),
        ),
        catalog: () {
          final currency = getIt<LocalCurrencyResolver>();
          return <AssistantTool>[
            SalesOverviewTool(getIt<DashboardDataSource>(), currency),
            TodayInvoicesTool(getIt<DailyOperationDataSource>(), currency),
            InvoiceDetailsTool(
              getIt<InvoiceCollectionDataSource>(),
              getIt<NewInvoiceDataSource>(),
            ),
            ProductSearchTool(getIt<ProductSearchDataSource>(), currency),
            LowStockTool(getIt<LowStockDataSource>()),
            TopSellingTool(getIt<TopSellingDataSource>(), currency),
            CustomerSearchTool(getIt<AccountSearchDataSource>(), currency),
            BranchProfitTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            SalesReportTool(
              getIt<MainReportsDataSource>(),
              getIt<BranchDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            ExpensesSummaryTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            RevenuesSummaryTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            CashMovementsTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              getIt<DashboardDataSource>(),
              currency,
            ),
            InvoicesProfitTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            ItemsProfitTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            ItemMovementTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
            ),
            StockBalanceTool(
              getIt<MainReportsDataSource>(),
              getIt<ReportsLookupDataSource>(),
              currency,
            ),
            CustomerStatementTool(
              getIt<CustomerSupplierDataSource>(),
              getIt<CustomerStatementDataSource>(),
              getIt<CustomerAccountReportSourceDataSource>(),
              currency,
            ),
            CustomerInvoicesTool(getIt<InvoiceCollectionDataSource>(), currency),
            CustomerBalancesTool(getIt<CustomerSupplierDataSource>(), currency),
            StoreSetupTool(
              getIt<BranchDataSource>(),
              getIt<ReportsLookupDataSource>(),
              getIt<PayWaysDataSource>(),
              getIt<CategoryDataSource>(),
            ),
          ];
        },
      ),
    );
  }
}
