part of 'services_imports.dart';

final getIt = GetIt.instance;

Future<void> setup() async {
  getIt.registerLazySingleton<Dio>(
    () =>
        Dio(
            BaseOptions(
              baseUrl: EndPoints.baseUrl,
              receiveDataWhenStatusError: true,
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 30),
              headers: {
                'Accept': 'application/json',
                'Accept-Language': 'ar',
                'Content-Type': 'application/json',
              },
            ),
          )
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                final hive = getIt<HiveServiceImpl>();

                // BaseUrl الخاص بالعميل بعد Activation
                final activatedBaseUrl = hive.getBaseUrl();

                if (activatedBaseUrl != null &&
                    activatedBaseUrl.trim().isNotEmpty) {
                  options.baseUrl = activatedBaseUrl;
                } else {
                  options.baseUrl = EndPoints.baseUrl;
                }

                // JWT فقط لو المستخدم عامل Login
                final token = hive.getJwtToken();

                if (token != null && token.isNotEmpty) {
                  options.headers['Authorization'] = 'Bearer $token';
                }

                handler.next(options);
              },
            ),
          )
          ..interceptors.addAll([
            if (kDebugMode)
              LogInterceptor(
                request: true,
                requestHeader: true,
                requestBody: true,
                responseHeader: true,
                responseBody: true,
                error: true,
              ),
          ]),
  );
  getIt.registerLazySingleton<ApiConsumer>(
    () => BaseApiConsumer(
      dio: getIt<Dio>(),
      // SEC-006: any 401 on an authenticated request goes to the one session
      // manager, which decides (by token, not by body) whether it expired.
      onUnauthorized: ({String? requestAuthHeader}) => getIt<SessionManager>()
          .handleUnauthorized(requestAuthHeader: requestAuthHeader),
      // A 401 from login means "wrong credentials", never "session expired".
      publicEndpoints: const {EndPoints.logIn},
    ),
  );
  getIt.registerLazySingleton<GenericDataSource>(
    () => GenericDataSource(getIt<ApiConsumer>()),
  );
  getIt.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService.instance,
  );

  getIt.registerSingleton<SyncManager>(SyncManager());

  // Phase-01 RBAC: single source of truth for the current user's permissions.
  // Reads the cached user lazily through IUserCache, so it can be registered
  // before/after the Hive locator as long as it isn't *used* until Hive is up.
  getIt.registerLazySingleton<PermissionService>(
    () =>
        PermissionService(userReader: () => getIt<IUserCache>().getUserModel()),
  );

  // Phase-02 (D-02): the one centralized logout / session-termination path.
  // Used by both the Settings logout action and the Dio 401 handler.
  getIt.registerLazySingleton<SessionManager>(
    () => SessionManager(
      clearStoredSession: () => HiveServiceImpl.instance.clearSession(),
      permissions: getIt<PermissionService>(),
      currentToken: () => HiveServiceImpl.instance.getJwtToken(),
      notifySessionExpired: () {
        // Shown once per expiry, after the Login route is in place.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppSnackBar.warning(null, 'session_expired'.tr());
        });
      },
      resetScopedState: () {
        // Reset user-scoped in-memory singletons so a new account doesn't
        // inherit the previous user's state. BasketBloc is the only
        // user-scoped *singleton* (Sales/Branch/InvoiceSetup/Home are
        // factories → recreated fresh when MainScreen rebuilds).
        if (getIt.isRegistered<BasketBloc>()) {
          getIt.resetLazySingleton<BasketBloc>();
        }
      },
      navigateToLogin: () {
        // Defer past the current frame (a 401 fires inside a Dio callback),
        // then replace the whole stack so no protected route survives.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NavigationService.navigatorKey.currentState?.pushAndRemoveUntil(
            LoginScreen.route(),
            (route) => false,
          );
        });
      },
    ),
  );

  await SharedReportsServiceLocator.init(getIt: getIt);
  await AuthServiceLocator.execute(getIt: getIt);
  await HomeServiceLocator.init(getIt: getIt);
  await HiveServiceLocator.init(getIt: getIt);
  await SalesServiceLocator.init(getIt: getIt);
  await BasketServiceLocator.init(getIt: getIt);
  await InvoicesServiceLocator.init(getIt: getIt);
  await ReportsServiceLocator.init(getIt: getIt);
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
  await AiAssistantServiceLocator.init(getIt: getIt);

  // Build the initial permission snapshot from any user already cached in Hive
  // (e.g. an app relaunch that skips the login screen).
  getIt<PermissionService>().refresh();
}
