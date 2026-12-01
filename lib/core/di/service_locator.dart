part of 'services_imports.dart';

final getIt = GetIt.instance;

Future<void> setup() async {
  getIt.registerLazySingleton<SecureStorage>(() => PlatformSecureStorage());
  getIt.registerLazySingleton<CryptoService>(() => CryptoService());
  getIt.registerLazySingleton<CryptoKeyManager>(
    () => CryptoKeyManager(
      storage: getIt<SecureStorage>(),
      crypto: getIt<CryptoService>(),
    ),
  );

  getIt.registerLazySingleton<BaseUrlProvider>(
    () => BaseUrlProvider(
      activatedBaseUrl: () => getIt<HiveServiceImpl>().getBaseUrl(),
      defaultBaseUrl: () => EndPoints.baseUrl,
    ),
  );
  getIt.registerLazySingleton<Dio>(
    () => DioFactory.createApiClient(
      baseUrlProvider: getIt<BaseUrlProvider>(),
      tokenReader: () => getIt<HiveServiceImpl>().getJwtToken(),
    ),
  );
  getIt.registerLazySingleton<ApiConsumer>(
    () => BaseApiConsumer(
      dio: getIt<Dio>(),
      onUnauthorized: ({String? requestAuthHeader}) => getIt<SessionManager>()
          .handleUnauthorized(requestAuthHeader: requestAuthHeader),
      publicEndpoints: const {EndPoints.logIn},
    ),
  );
  getIt.registerLazySingleton<GenericDataSource>(
    () => GenericDataSource(getIt<ApiConsumer>()),
  );
  getIt.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService.instance,
  );

  getIt.registerSingleton<SyncManager>(
    SyncManager(
      connectivity: () => getIt<ConnectivityService>().onConnectivityChanged,
    ),
  );

  getIt.registerLazySingleton<PermissionService>(
    () =>
        PermissionService(userReader: () => getIt<IUserCache>().getUserModel()),
  );

  getIt.registerLazySingleton<SessionManager>(
    () => SessionManager(
      clearStoredSession: () => HiveServiceImpl.instance.clearSession(),
      permissions: getIt<PermissionService>(),
      currentToken: () => HiveServiceImpl.instance.getJwtToken(),
      notifySessionExpired: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppSnackBar.warning(null, 'session_expired'.tr());
        });
      },
      resetScopedState: () {
        if (getIt.isRegistered<BasketBloc>()) {
          getIt.resetLazySingleton<BasketBloc>();
        }
      },
      navigateToLogin: () =>
          resetNavigationTo(NavigationService.navigatorKey, LoginScreen.route),
    ),
  );

  await SharedReportsServiceLocator.init(getIt: getIt);
  await AuthServiceLocator.execute(getIt: getIt);
  await HomeServiceLocator.init(getIt: getIt);
  await HiveServiceLocator.init(getIt: getIt);
  await SalesServiceLocator.init(getIt: getIt);
  await BasketServiceLocator.init(getIt: getIt);
  await InvoicesServiceLocator.init(getIt: getIt);
  await SettingsServiceLocator.init(getIt: getIt);
  await NewInvoiceServiceLocator.init(getIt: getIt);
  await InvoiceSetupServiceLocator.init(getIt: getIt);
  await InvoiceCollectionServiceLocator.init(getIt: getIt);
  await LiveSalesReportServiceLocator.init(getIt: getIt);
  await EntriesServiceLocator.init(getIt: getIt);
  await BarrenServiceLocator.init(getIt: getIt);
  await InvoiceProfitServiceLocator.init(getIt: getIt);
  await ExpenseAnalysisServiceLocator.init(getIt: getIt);
  await RevenueAnalysisServiceLocator.init(getIt: getIt);
  await ItemProfitServiceLocator.init(getIt: getIt);
  await ReceiptsAndPaymentsMovementServiceLocator.init(getIt: getIt);
  await CustomerAccountStatementServiceLocator.init(getIt: getIt);
  await BranchProfitServiceLocator.init(getIt: getIt);
  await ItemMovementServiceLocator.init(getIt: getIt);
  await ItemMovementBalanceServiceLocator.init(getIt: getIt);
  await ReceiptDesignerServiceLocator.init(getIt: getIt);
  await DocumentPrintingServiceLocator.init(getIt: getIt);
  await AiAssistantServiceLocator.init(getIt: getIt);

  getIt<PermissionService>().refresh();
}
