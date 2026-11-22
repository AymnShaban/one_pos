# API Map — TheOne POS (`one_pos`)

Generated 2026-11-19 from the working tree on branch `feature/live-sales-report-ui`
(including the uncommitted refactor). Everything here was read from code; anything
that could not be confirmed from the client side is marked **unverified**.
Paths are relative to the repo root.

Legend
- **Class**: `READ_ONLY` (no server-side state change), `WRITE` (creates/updates
  business data), `DESTRUCTIVE` (deletes/cancels/deactivates).
- **Sens.**: `PII` = personal data (customer/employee names, phones, addresses,
  user identities); `FIN` = financial (prices, costs, profit, balances, cash);
  `—` = low sensitivity (reference/lookup data).
- **Perm.**: see "Permissions" below. Unless stated, no screen in this app is
  wrapped in a `PermissionGuard`, so access is decided by the backend (JWT) only.
- There is **no use-case / repository layer** for networking. The pattern is
  always: Screen → Bloc/Cubit → `*DataSource` → `GenericDataSource` →
  `ApiConsumer` (Dio). (`feature/main/support` has a repository but makes no
  HTTP calls.)

---

## 1. Networking layer

### 1.1 Two servers, base URL chosen by activation

| Server | Base URL | Used for |
|---|---|---|
| **Activation server** (fixed) | `http://54.39.132.162/CustomerActivationAPI/` (const `_activationBaseUrl` in `lib/feature/auth/data_source/auth_data_source.dart`) | Device activation only. Uses its **own** `Dio` instance (`AuthDataSourceImpl._activationDio`), not the shared one: no JWT, no logging interceptor, no Failure mapping. Bodies are signed with `signRequest(body)` (`lib/core/network/cryptography.dart`) and the config response is AES-GCM encrypted (`decryptAesGcm`). |
| **Tenant ERP API** (per customer) | Default `EndPoints.baseUrl = "http://78.89.159.126:9494/TheOneERPAPI"` (`lib/core/constant/end_points.dart`, comment "mazyad"). At runtime it is **replaced on every request** by `HiveServiceImpl.getBaseUrl()` if non-empty. | Every other endpoint. |

How the tenant URL is chosen: `ActivationBloc` → `AuthDataSource.getDeviceConfig(...)`
POSTs the activation code (`XXXX-XXXX-XXXX-XXXX`) + device info to
`Device/GetDeviceConfig`. The decrypted `ActivationModel` carries `BaseURL`
(plus `DBName`, `Server`, `ConnectionID`, …). The bloc saves it in Hive. The Dio
`onRequest` interceptor in `lib/core/services/service_locator/service_locator.dart`
then sets `options.baseUrl = hive.getBaseUrl()` (fallback `EndPoints.baseUrl`).
**Tenancy is therefore implicit in the base URL** (each customer has their own ERP
API/DB). No tenant/company header is sent.

### 1.2 Shared Dio client (`service_locator.dart` → `setup()`)
- `BaseOptions`: connect/receive/send timeout 30 s; `receiveDataWhenStatusError: true`.
- Default headers: `Accept: application/json`, `Content-Type: application/json`,
  **`Accept-Language: ar` (hard-coded; it is never updated when the UI locale
  changes)**. Language is sent per-request in some bodies instead
  (`language`, `cultureName`, `isArabic`, `arabic`, `culture`, see each endpoint).
- Interceptors, in order:
  1. `InterceptorsWrapper.onRequest`: base-URL swap (above) + `Authorization: Bearer <jwt>`
     if `hive.getJwtToken()` is non-empty.
  2. `LogInterceptor` (full request/response headers and bodies) **only in `kDebugMode`**.
- **No refresh-token interceptor and no encryption interceptor.** (A comment in
  `invoice_collection_data_source.dart` mentions an "encryption interceptor"; none exists.)
- Registered singletons: `Dio` → `ApiConsumer` (`BaseApiConsumer`) → `GenericDataSource`.

### 1.3 Auth / session
- Login: `POST /api/Auth/login` returns the user object with `token` (JWT).
  `LoginDataSourceImpl._persist` stores the token, the `UserModel`, user id, seller
  name, `haveDiscount`, then refreshes `PermissionService`.
- 401 handling (`BaseApiConsumer._handleDioError`): `SessionManager.shouldInvalidateOn401`
  compares the request's `Authorization` header with the current token; only a 401
  for the **current** token triggers `SessionManager.logout()` (clears Hive session,
  resets `BasketBloc`, navigates to `LoginScreen`).

### 1.4 Error mapping (`lib/core/http/api_consumer.dart`, `lib/core/http/failure.dart`)
All calls return `Either<Failure, T>` (`lib/core/http/either.dart`).

| Condition | Failure | Side effect |
|---|---|---|
| cancel / connect / receive / send timeout | `ServerFailure` (Arabic message) | snackbar |
| 401 | `UnauthorizedFailure` | logout if the token is current |
| 402 | `PaymentFailure` | — |
| 404 | `ServerFailure('404')` | snackbar |
| 407 | `SyncAppFailure` ("app opened on another device") | — |
| 409 | `VerifyOTPFailure` | — |
| 413 | `ServerFailure('File size is too large')` | snackbar |
| 503 | `ServerFailure('network failure …')` | — |
| other 4xx/5xx with `{message, result:{field:[errors]}}` | `ValidationFailure(errors)` | snackbar with the first error |
| other 4xx/5xx with `{message}` | `ServerFailure(message)` | — |
| connection error | `NetworkFailure` | snackbar |
| bad certificate / unknown | `ServerFailure` / `UnknownFailure` | — |
| JSON shape mismatch in `GenericDataSource` | `ParsingFailure` | — |

Other behaviour:
- `BaseApiConsumer.get` **retries failed GETs twice, 5 s apart** (`retryApiCall`,
  `maxRetries = 2`). POST/PUT/DELETE are not retried.
- `GenericDataSource.fetchData` **swallows parse errors and returns `Right([])`**.
  An empty list can mean "no data" or "unparseable payload".
- `GenericDataSource.postData<String>`: a `200` Map without `invoiceID`/`InvoiceID`
  but with a `message` string becomes `Left(ServerFailure(message))` (business-rule
  rejection on invoice create).
- `fetchData` removes null/empty-string query params; `fetchResult` does not.

### 1.5 Response envelopes
`GenericDataSource._asList` accepts a top-level JSON array, `{ "data": [...] }`, or
`{ "result": [...] }`. Single objects are taken as-is; primitives are wrapped as
`{ "data": value }`. Report endpoints generally return a typed object (`rows`,
`items`, `pages`, `accounts`, …), see each row.

### 1.6 Pagination
- Shared params: `PaginationParams(page, limit = 15).toJson()` →
  `pageNumber`, `pageSize` (`lib/core/params/pagination_params.dart`).
- Client helper `PaginationHandler` (`lib/core/helper/paginatation_helper.dart`):
  pages start at **1**, default page size **15**, and loading stops when a page
  returns fewer than `pageSize` items. There is no total-count envelope.
- Not uniform: `searchProducts` sends `Page`/`PageSize`. `subCategoryProducts`
  ignores pagination (TODO in code). Report endpoints are not paginated
  (the live-sales response has its own `pages[]` grouping).

### 1.7 Date conventions (varies per endpoint)
| Format | Endpoints |
|---|---|
| `yyyy-MM-dd` | invoice create/edit `invoiceDate`; live sales `fromDate/toDate`; invoice profit; vouchers report (EtMovement); customer statement; item-balance (`stDate/enDate`) |
| ISO-8601 with time (`DateTime.toIso8601String()`) | branch profit; expense analysis; revenue analysis; item movement; vouchers `PostEntry` `creationDateTime`/`checkDueDate`; journal entry |
| UTC ISO (`toUtc().toIso8601String()`) for start + local ISO for end | item profit (inconsistent, see §Dead/inconsistent) |
| `yyyy/MM/dd` | invoice collection `CreationDateTime`, `CheckDueDate` (comment: server rejects `dd/MM/yyyy` with 400) |
| Response dates | strings parsed with `DateTime.tryParse` (e.g. `invoiceDate`, `blDate`) |

### 1.8 Currency conventions
- Currencies come from `GET /api/Currency/GetCurrencies`: `CurrencyID`, `Rate`,
  `PricesDigits` (e.g. `"0.000"`), `PartPrecition` (e.g. 1000). The sample in
  `end_points.dart` is Kuwaiti Dinar (`د.ك.`, 3 decimals).
- Write bodies carry `currencyID`/`CurrencyId` + `rate`/`CurrencyRate`. Reports
  carry `currencyID` + `exchangeRate` (invoice profit) or `currencyRate` (vouchers),
  or `SelectedCurrencyDto` + `CurrencyRate` (customer statement, default `'1'`/`'1'`).
- Amounts are plain JSON numbers (some response fields are strings, e.g.
  `DailyOperationModel.finalValue`).

### 1.9 Branch / store / user / employee scoping
- **User**: JWT only. `GetCompanyBranchesByUserIDV2` resolves the user from the JWT.
- **Branch**: sent explicitly: `companyBranchID` (invoice), `branchId`
  (patterns, fill-account list, vouchers), `GBranchID` (sub-categories), `BranchID`
  (voucher types), `branchIDs`/`branchIds`/`selectedCompanyBranchDtos`/`branchId`
  (reports). Client-side defence: `BranchBloc`
  (`lib/feature/main/invoice_setup/manager/branch_bloc/branch_bloc.dart`) filters
  branches with `PermissionService.isBranchAllowed`. The **report** branch pickers
  (`/api/GBranch` via `BranchesBloc`) are **not** filtered client-side.
- **Store**: `storeCode` (stock taking), `storeId` (reports, invoice line expiry).
  `isStoreAllowed` exists but is not called anywhere.
- **Employee**: `EmployeeID` query param on customer search, taken from the cached
  user (`employeeId` ?? `userId`).
- **Shift / cash drawer**: **no shift endpoints exist** in this app.

### 1.10 Permissions (`lib/core/permissions/`)
- `PermissionService` (`permission_service.dart`) is built from `UserModel`. Only
  these signals are **verified**: `full_Access`, `showPrice`,
  `userBranchesList`/`userBranches`, `userStoresList`/`userStores`, `employeeID`.
  `accessPermission`, `accBR`, `ciAccP` are opaque and not interpreted.
- `AppFeature` values `pos, salesInvoice, discount, customerAccounts,
  supplierAccounts, accountingEntries, invoiceCollection, stockTaking, reports,
  settings` all return `PermissionDecision.unknownContract`, which **permits**.
  Only `prices` (→ `showPrice`/full access), `branchSelection` and `storeSelection`
  can actually deny.
- Usage in the UI: `PriceGuard` masks amounts in
  `lib/core/widgets/product_item/widgets/product_price_section.dart` and
  `lib/feature/main/new_invoice/presentation/widgets/invoice_summary/invoice_summary_totals_section.dart`.
  `PermissionGuard` is **never used**. So in each table below, "Perm." gives the
  **nominal** `AppFeature` that would apply, and the effective rule is
  "authenticated JWT; backend decides".
- Prices/costs/profit in report responses are **not** masked by `PriceGuard`.

---

## 2. Endpoints by module

Column key: **M** = HTTP method. DS = datasource. All DS files are under
`lib/feature/...` unless shown otherwise.

### 2.1 Activation (activation server, not the tenant API)
DS: `AuthDataSourceImpl`, `lib/feature/auth/data_source/auth_data_source.dart`.
Callers: `ActivationBloc` (`lib/feature/auth/bloc/activation_bloc/activation_bloc.dart`),
`SettingsBloc` (`lib/feature/main/settings/manager/settings_bloc/settings_bloc.dart`).

| Path | M | Purpose / screen | Request | Response | Class | Sens. |
|---|---|---|---|---|---|---|
| `Device/GetDeviceConfig` (raw string `_activationEndpoint`) | POST | Activate the device and get the tenant config. ActivationScreen (manual/barcode/NFC code). DS `getDeviceConfig` | JSON `{activationCode:"K1-K2-K3-K4", deviceCode, deviceTypeID:1, deviceWifiMAC, deviceModel, deviceName, deviceIMEI(=deviceName), deviceToken:"DeviceToken"}` + signature headers | AES-GCM-encrypted text → `ActivationModel` (`BaseURL`, `DBName`, `Server`, `UserName`, `PassWord`, `PublicKey`, `PrivateKey`, `Authorization`, `Signature`, `LastLoginName`, `LastLoginPassword`, …). "No Configuration was found for this Serial." → `no_configuration_found` | WRITE (binds the device; saves the code locally) | **Highly sensitive** (DB credentials) |
| `Device/CheckDeviceActivate` (raw string `_checkActivationEndpoint`) | POST | Re-check that the device is still active (ActivationBloc `checkDeviceActivation`) | Same body shape as above with `activationCode` | `{isSuccess:bool, value:bool}`. 400/403 → `device_deactivated` | READ_ONLY | — |
| `Device/DeviceDeactivate` (inline raw string) | GET | Settings → reset activation (`deactivateDevice`) | query `activationCode` + signature headers | 200 = OK | **DESTRUCTIVE** (deactivates the device; GET with a side effect) | — |

### 2.2 Auth & address lookup (tenant API)

| Path (const) | M | Purpose / screen | Request | Response | Wrapper | Perm. | Class | Sens. |
|---|---|---|---|---|---|---|---|---|
| `/api/Auth/login` (`logIn`) | POST | Login screen | `{userName:str, password:str, rememberMe:bool=true}` (no JWT) | `UserModel` (`lib/feature/auth/models/user_model.dart`): `usID`, `usName`, `fullUserName`, `employeeID`, `token`, `accessPermission`, `accBR`, `showPrice`, `ciAccP`, `full_Access`, `userBranches(List)`, `userStores(List)` | `LoginDataSourceImpl.login`, `lib/feature/auth/data_source/login_data_source.dart`; `LogInBloc` | none (public) | READ_ONLY (creates a session) | PII + credentials |
| `/api/Areas` (`getAreas`) | GET | Areas for an address step | — | `List<AreasModel>` | `GetAreasDataSourceImpl.getAreas`, `lib/feature/auth/data_source/get_areas_datasource.dart`; `AreasBloc` | — | READ_ONLY | — |
| `/api/Areas/GetAreaByGovernorateId` (`getAreaByGovernorateId`) | GET | Areas of one governorate | query `GovernorateId:int` (concatenated into the URL) | `List<AreasModel>` | same DS `.getAreasByGovernorateId`; `AreasBloc` | — | READ_ONLY | — |
| `/api/Governorates` (`governorates`) | GET | Governorate list | — | `List<GovernoratesModel>` | same DS `.getGovernorates`; `GovernoratesBloc` | — | READ_ONLY | — |

Note: the three address endpoints are wired to blocs, but the widget that uses
`AreasBloc` (`AddressStepWidget`, `lib/feature/auth/presentation/widgets/selected_area.dart`)
is not referenced by any screen, and `GovernoratesBloc` is only registered. They are
effectively **unreachable** (legacy e-commerce code).

### 2.3 Home dashboard
Module barrel `lib/feature/main/home/home_imports.dart`. Screen: `HomeTab` / `MainScreen`
(`lib/feature/main/home/presentation/screens/`). Nominal perm.: `AppFeature.reports`
(unknownContract → allowed). Wrapper: `GenericDataSource`.

| Path (const) | M | Purpose | Request | Response | DS + bloc | Class | Sens. |
|---|---|---|---|---|---|---|---|
| `/api/Dashboard/balances` (`getDashboardBalances`) | GET | Home KPI cards + sales charts | — (scoped by JWT) | `DashboardBalancesModel`: `cashOnHandParentBalance`, `cashBanksParentBalance`, `sumCashBanks`, `customersBalance`, `suppliersBalance`, `salesTotal`, `salesReturnTotal`, `dailySales[{day,total}]`, `monthlySales[{month,total}]` (getter `todayTotal` = today's entry) | `DashboardDataSourceImpl.getBalances` (`home/data_source/dashboard_data_source.dart`); `HomeBloc` (`home/manager/home_bloc/home_bloc.dart`) | READ_ONLY | FIN |
| `/api/BLI/GetTodayBills` (`getDailyOperation`) | GET | "Daily operations" list (today's invoices/bills) | — | `List<DailyOperationModel>`: `id`, `blNo`, `blDate`, `finalValue`(string), `patternName`, `patternEnName` | `DailyOperationDataSourceImpl.getDailyOperations` (`home/data_source/daily_operation_datasource.dart`); `DailyOperationsBloc` (`home/manager/today_bills_bloc/daily_operation_bloc.dart`) | READ_ONLY | FIN |
| `/api/MTI/GetLowStockItems` (`getLowStockItems`) | GET | Low-stock card | query `top:int` (default 5) | `List<LowStockItemModel>`: `mtid`, `mtName`, `mteName`, `totalQty` | `LowStockDataSourceImpl.getLowStockItems` (`home/data_source/low_stock_datasource.dart`); `LowStockBloc` | READ_ONLY | — |
| `/api/MTI/GetTopSellingItems` (`getTopSellingItems`) | GET | Top-selling card | query `top:int` (default 10 in impl, 5 in interface), `sortBy:str` (`'qty'`) | `List<TopSellingItemModel>`: `itemCode`, `arName`, `enName`, `totalQty`, `totalRevenue` | `TopSellingDataSourceImpl.getTopSellingItems` (`home/data_source/top_selling_datasource.dart`); `TopSellingBloc` | READ_ONLY | FIN |

Caveat: `HomeBloc` shows "Costs" = `suppliersBalance` and "Net profit" =
`salesTotal − suppliersBalance`. These are **not** real cost/profit figures.

### 2.4 POS catalogue: categories, products, barcode
Nominal perm.: `AppFeature.pos` (+ `prices` for the price display via `PriceGuard`).

| Path (const) | M | Purpose / screen | Request | Response | DS + bloc | Class | Sens. |
|---|---|---|---|---|---|---|---|
| `/api/Category/GetMainCategory` (`getMainCategory`) | GET | New-invoice main categories | — | `List<CategoryModel>` (`new_invoice/models/category_model.dart`): `CategoryId`, `CategoryArName`, `CategoryEnName` | `CategoryDataSourceImpl.getMainCategories` (`main/new_invoice/data_source/category_data_source.dart`); `CategoryBloc` (`new_invoice/manager/category_bloc/category_bloc.dart`) | READ_ONLY | — |
| `/api/Category/GetSubCategory` (`getSubCategory`) | GET | (a) New-invoice sub-categories; (b) Sales-tab category chips | (a) query `Parent:int`, `GBranchID:int`; (b) **no params** | (a) `List<CategoryModel>`; (b) `List<SalesCategoryModel>`: `categoryId`, `categoryCode`, `categoryArName/EnName`, `parentCategory*`, `categoryImage`, `invisibleCategory`, `stopedCategory` | (a) `CategoryDataSourceImpl.getSubCategories`; (b) `SalesCategoryDataSourceImpl.getCategories` (`main/sales/data_source/category_data_source.dart`), `SalesCategoryBloc` | READ_ONLY | — |
| `/api/Product/GetByCategory` (`getProductsByCategory`) | GET | Products of a category (new invoice) | query `categoryId:int`, `ACID:int` (customer account id), `pageNumber`, `pageSize` (15). `branchId` is accepted by the DS method but **not sent** | `List<ItemModel>` (`lib/core/models/item_model.dart`) | `ProductSearchDataSourceImpl.getProductsByCategory` (`main/new_invoice/data_source/product_search_data_source.dart`); `ProductBloc` (`new_invoice/manager/product_bloc/product_bloc.dart`) | READ_ONLY | FIN (prices) |
| `/api/Product/GetProductsByPatternIdAndGroupIdV1` (`subCategoryProducts`) | GET | Sales-tab product grid | query `patternId:int`, `groupId:int` (no pagination) | `List<ItemModel>` | `SalesDataSourceImpl.getProducts` (`main/sales/data_source/sales_data_source.dart`); `SalesBloc` | READ_ONLY | FIN |
| `/api/Product/GetAllProductsByFilterToAllGroups` (`searchProducts`) | GET | Product text search (Sales tab → ProductSearchScreen) | query `patternId:int`, `Search:str`, `Page:int`, `PageSize:int` | `List<ItemModel>` | `ProductSearchDataSourceImpl.searchProducts`; `ProductSearchBloc` (`main/sales/manager/product_search_bloc/product_search_bloc.dart`) | READ_ONLY | FIN |
| `/api/Product/by-barcode/{barcode}` (`productByBarcode` + path) | GET | Barcode scan on the Sales tab and in stock taking | path `barcode:str` | single `ItemModel`, wrapped by the DS into a 1-item list. Comment: minimal shape `{id, mtName, barcode, sale, qty}` | `ProductSearchDataSourceImpl.searchByBarcode`; callers `SalesTab` (`main/sales/presentation/screens/sales_tab.dart`), `InvoiceCubit` (`barren/presentation/cubit/invoice_cubit.dart`) | READ_ONLY | FIN |

Main `ItemModel` keys: `id`/`productID`, `productCode`, `productArName`/`mtName`,
`productEnName`/`mteName`, `barCode`/`barcode`, `price`, `sale`, `retail`, `whole`,
`halfWhole`, `billPrice`, `priceAfterDiscount`, `qty`, `stockQuantity`,
`customerQuantity`, `salesQuantity`, `unitID`, `unitName`, `unitEnName`, `unitVal`,
`defaultUnitArName/EnName`, `categoryId`, `categoryArName/EnName`,
`product_UnitsandPrices`, `productcImage`, `isFavorite`, color/size/description1..10.

### 2.5 Invoice setup: branches, patterns, currencies, pay ways

| Path (const) | M | Purpose | Request | Response | DS + bloc | Perm. | Class | Sens. |
|---|---|---|---|---|---|---|---|---|
| `/api/GBranch/GetCompanyBranchesByUserIDV2` (`getCompanyBranchesByUser`) | GET | Branch picker in Sales tab / New invoice / Collection | — (user from JWT) | `List<BranchModel>` (`invoice_setup/models/branch_model.dart`): `id`/`BranchID`, `braCode`, `braName`, `braEName`, `currencyID`, `deactivated`, `codeAndArabicName`, … | `BranchDataSourceImpl.getBranches` (`main/invoice_setup/data_source/branch_data_source.dart`); `BranchBloc` (filters deactivated + `isBranchAllowed`) | `branchSelection` (enforced client-side) | READ_ONLY | — |
| `/api/BSR/GetInvoiceSettingByBranchID` (`getInvoiceSettingByBranch`) | GET | Invoice patterns for the chosen branch | query `branchId:int` | `List<InvoicePatternModel>`: `patternID`, `patternName`, `patternEnglishName`, `patternType` (1 inputs, 2 outputs, 3 transfer, 4 no-effect), `supposeType` (1 purchase, 2 sale, 3 sales return, 4 purchase return, 5/6 sent/received entries, 7 order, 8 price quote, 9/10 store transfer, 11 opening stock, 12–15 adjustments), `storeID`, `currencyID`, `costCenterID`, material/extra accounts, `cashOnly`, `payWayID`, `payByAccount` | `InvoiceSetupDataSourceImpl.getPatternsByBranch` (`main/invoice_setup/data_source/invoice_setup_data_source.dart`); `InvoiceSetupBloc` | `salesInvoice` | READ_ONLY | — |
| `/api/Currency/GetCurrencies` (`getCurrencies`) | GET | Currency + rate picker | — | list of `CurrencyID`, `CurrencyName`, `CurrencyEName`, `Rate`, `CurrencySymbol`, `PricesDigits`, `PartPrecition`, … | **3 wrappers**: `InvoiceSetupDataSourceImpl.getCurrencies` (`invoice_setup/models/currency_model.dart`); `InvoiceCollectionDataSourceImpl.getCurrencies` (raw maps); `ReportsLookupDataSource.getCurrencies` (cached, `main_reports/shared/currencies/data/models/currency_model.dart`; `CurrenciesBloc`) | — | READ_ONLY | — |
| `/api/PayWay/GetPayWays` (`getPayWays`) | GET | Payment methods (cash/card/…) | — | `pwid`, `code_PW`, `name_PW`, `eName_PW`, `notes_PW`, `acID_ACI`, `acountCode`, `acountName`, `acountEnglishName`, `showInSales_PW`, `showInPurchase_PW` | **4 wrappers**: `PayWaysDataSourceImpl.getPayWays` (`main/basket/data_source/pay_ways_data_source.dart`, `basket/models/pay_way_model.dart`, `PayWaysBloc`); `NewInvoiceDataSourceImpl.getPayWays` (`PaymentWayModel`: `Code_PW`, `Name_PW`, `EName_PW`; PascalCase keys, see §3); `InvoiceCollectionDataSourceImpl.getPayWays` (raw maps); `ReportsLookupDataSource.getPayWays` (`main_reports/invoices_profit/data/models/pay_way_model.dart`) | — | READ_ONLY | — |

### 2.6 Sales invoice: create / edit / details (POS checkout)
DS: `NewInvoiceDataSourceImpl`, `lib/feature/main/new_invoice/data_source/new_invoice_data_source.dart`.
Bloc: `NewInvoiceBloc` (`new_invoice/manager/new_invoice_bloc/new_invoice_bloc.dart`),
`InvoiceDetailsBloc` (`new_invoice/manager/invoice_details_bloc/invoice_details_bloc.dart`).
Nominal perm.: `salesInvoice` (+ `discount` for discounts). Effective: JWT only.

| Path (const) | M | Purpose / screen | Request | Response | Class | Sens. |
|---|---|---|---|---|---|---|
| `/api/SalesInvoice/GetLastInvoiceByInvoiceID` (`getLastInvoiceByPattern`) | GET | Next invoice number preview for a pattern | query `InvoiceID:int` (= **pattern id**) | primitive/string. DS returns `int.tryParse(data) + 1` | READ_ONLY | — |
| `/api/SalesInvoice/PostInvoice` (`createSalesInvoice`) | POST | **Create a sales invoice** (Basket checkout `build_checkout_button.dart`, InvoiceSummaryScreen, `CreateInvoiceFromSales`). Comment in `end_points.dart`: purchase invoices also use this endpoint with a `PurchaseInvoicePayWays` key (unverified, no purchase UI exists) | `CreateInvoiceRequest` (`new_invoice/models/invoice_request_model.dart`): `invoiceID` (pattern id), `invoiceDate` `yyyy-MM-dd`, `companyBranchID`, `remainder`, `prePaid`, `currencyID`, `rate`, `customerID?`, `totalValue`, `totalAddition`, `totalDiscount`, `finalValue`, `payingType` (pay-way code), `salesInvoiceItems[{productID,rowNumber,quantity,price,notes,rowSate:'N'/'U'/'D',discountPercent,expireDate?,BatchNo?,storeID?}]`, `salesInvoicePayWays[{payingValue,payingType,referenceNo,payWayName,payWayEnName}]`, `address`, `createdBy`, `latitude`, `longitude` | JSON returned as a String. Must contain `invoiceID`/`InvoiceID` (+ invoice number), otherwise `message` → failure | **WRITE** (financial + stock) | FIN, PII (customer, GPS) |
| `/api/SalesInvoice/GetInvoiceForEdit` (`getInvoiceForEdit`) | GET | Invoice details / print / edit (InvoiceDetailsScreen, opened after checkout from `basket_screen.dart`) | query `invoiceId:int`, `invoiceNo:int` (both from the create response) | `InvoiceDetailsModel` (`new_invoice/models/invoice_details_model.dart`): `invoiceID`, `invoiceNo`, `invoiceDate`, `invoiceTypeID` (≠1 is shown as a return), `companyBranchID/Name`, `customerName`, `createdBy`, `currencySymbol`, `rate`, `payingType`, `totalValue`, `totalDiscount`, `totalAddition`, `finalValue`, `taxBill`, `notes`, items[`productCode`, `productArName/EnName`, `barCode`, `quantity`, `price`, `discount`, `addation`, `unitName`, `storeName`], payWays[`payWayName`, `payWayEnName`, `localValue`], discounts[`accountArName/EnName`] | READ_ONLY | FIN, PII |
| `/api/SalesInvoice/Edit` (`editSalesInvoice`) | **PUT** | Save edits to an existing invoice (InvoiceSummaryScreen in edit mode) | `EditInvoiceRequest`, **PascalCase**: `InvoiceID`, `InvoiceNo`, `InvoiceDate`, `CompanyBranchID`, `PayingType`, `Remainder`, `CurrencyID`, `PrePaid`, `Rate`, `CustomerID`, `TotalValue`, `TotalAddition`, `TotalDiscount`, `Createdby`, `notes`, `FinalValue`, `SalesInvoiceItems[...]` (rows with `rowSate` `D` = delete line), `SalesInvoicePayWays[...]` | `updateData<String>`: `redirect_url` or `""` (body otherwise ignored) | **WRITE** (can delete lines) | FIN |

Printing makes **no API call**. `ReceiptPrintPipeline` renders the
`InvoiceDetailsModel` locally (Bluetooth ESC/POS, built-in PAX printer, or PDF).

### 2.7 Customer lookup (basket)

| Path (const) | M | Purpose | Request | Response | DS + bloc | Perm. | Class | Sens. |
|---|---|---|---|---|---|---|---|---|
| `/api/ACI/GetCustomersAccountToEmployee` (`getCustomersAccountToEmployee`) | GET | Pick the customer for a sale (basket account search) | query `search:str`, `EmployeeID:int` (cached user `employeeId` ?? `userId`). The constant's doc comment says `SearchKey`, but the code sends `search` | `List<CustomerAccountModel>` (`basket/models/customer_account_model.dart`): `AccountID`, `AccountCode`, `AccountName`, `AccountEnglishName`, `Balance`, `Phone1`, `FullAddress`, `CodeAndArabicName/EnglishName` (camel- and Pascal-case both accepted) | `AccountSearchDataSourceImpl.searchCustomers` (`main/basket/data_source/account_search_data_source.dart`); `AccountSearchBloc` | `customerAccounts` | READ_ONLY | **PII + FIN** (phone, address, balance) |

### 2.8 Invoice collection (receipt voucher against an invoice). UI is orphaned
DS: `InvoiceCollectionDataSourceImpl`, `lib/feature/main/invoice_collection/data_source/invoice_collection_data_source.dart`.
Blocs: `InvoiceCollectionBloc`, `InvoiceSearchBloc` (`invoice_collection/manager/`). Screen
`InvoiceCollectionScreen` is **not referenced by any navigation**, so this whole module is unreachable
in the current build. Constants lack the leading `/`; the DS prepends it.
Nominal perm.: `invoiceCollection`.

| Path (const) | M | Purpose | Request | Response | Class | Sens. |
|---|---|---|---|---|---|---|
| `api/VoucherSettings/GetReceiptsVouchersTypes` (`getReceiptsVouchersTypes`) | GET | Receipt-voucher types (fallback) | — | `List<BondTypeModel>`: `VoucherType`, `ArabicName`, `EnglishName`, `CustomerName` | READ_ONLY | — |
| `api/VoucherSettings/GetReceiptsVouchersTypesByBranchID` (`getReceiptsVouchersTypesByBranch`) | GET | Voucher types for a branch | query `BranchID:int` | `List<BondTypeModel>` | READ_ONLY | — |
| `api/SalesInvoice/GetSalesInvoiceByNumber` (`getSalesInvoiceByNumber`) | GET | Invoice picker by number | query `InvoiceNo:str` | `List<CollectionInvoiceRowModel>`: `InvoiceID`, `InvoiceNo`, `CustomerID`, `CustomerName`, `CustomerEnName`, `TotalValue`, `Remainder` | READ_ONLY | PII, FIN |
| `api/SalesInvoice/GetSalesInvoiceByCustomerName` (`getSalesInvoiceByCustomerName`) | GET | Invoice picker by customer name | query `CustomerName:str` | same | READ_ONLY | PII, FIN |
| `api/SalesInvoice/GetAllSalesInvoicesByCustomerID` (`getAllSalesInvoicesByCustomerId`) | GET | All invoices of a customer | query `CustomerID:int` | same | READ_ONLY | PII, FIN |
| `api/Voucher/InvoiceCollecting` (`invoiceCollecting`) | POST | **Create a collection (receipt) voucher** | `CollectionRequestModel.toMap()`: `BranchId`, `CreationDateTime` (`yyyy/MM/dd`), `Code_PW`, `CurrencyId`, `CurrencyRate`, `VoucherValue`, `CheckNumber`, `CheckDueDate` (`yyyy/MM/dd`), `Notes`, `VoucherType`, `InvoiceID`, `InvoiceNo`, `VoucherAccounts[{AcId, AgreementNo, KeyNet}]`, `VoucherNumber?` | `VoucherResponseModel`: `VoucherNumber`, `VoucherValue`, `AcId`, `AcName`, `BankAcName`, … | **WRITE** (payment) | FIN |
| `api/Voucher/UpdateInvoiceCollecting` (`updateInvoiceCollecting`) | PUT | Edit a collection voucher | same body, with `VoucherNumber` | Note: `updateData<String>` returns `redirect_url`/`""`, so the DS's `jsonDecode` of that string will fail (likely `ParsingFailure`, unverified at runtime) | **WRITE** | FIN |

(`getCurrencies` and `getPayWays` are also called here, see §2.5.)

### 2.9 Invoices list & legacy summary report. UI is orphaned

| Path (const) | M | Purpose | Request | Response | DS + bloc | Class | Sens. |
|---|---|---|---|---|---|---|---|
| `/api/Invoices` (`getInvoices`) | GET | Invoices list tab (`InvoicesTab`, not navigable) | `pageNumber`, `pageSize`, `search?`, `status?` (`completed`/`pending`/`cancelled`) | `List<InvoiceModel>`: `InvoiceId`, `InvoiceNumber`, `CustomerName`, `InvoiceDate`, `TotalAmount`, `RemainingAmount`, `ProductCount`, `Status` | `InvoicesDataSourceImpl.getInvoices` (`main/invoices/data_source/invoices_data_source.dart`); `InvoicesBloc` | READ_ONLY | PII, FIN |
| `/api/Invoices/Delete/{id}` (`deleteInvoice` + `/id`) | DELETE | Delete an invoice from that list | path `invoiceId:str` | ignored | `InvoicesDataSourceImpl.deleteInvoice`; `InvoicesBloc` | **DESTRUCTIVE** | FIN |
| `/api/Reports` (`getReport`) | GET | Legacy reports tab (`ReportsTab`, `ItemsBalanceReportScreen`, not navigable) | query `type:str`, `period:str` | `ReportSummaryModel`: `TotalSales`, `InvoicesCount`, `AverageInvoice`, `CashAmount`, `CardAmount`, `TotalAmount`, `TopProducts[{Rank, ProductName, UnitsSold, TotalAmount}]` | `ReportsDataSourceImpl.getReport` (`main/reports/data_source/reports_data_source.dart`); `ReportsBloc` | READ_ONLY | FIN |

It is unverified whether these three endpoints exist on the ERP API. Their PascalCase
"e-commerce" shapes differ from the rest of the ERP API.

### 2.10 Stock taking (جرد)
DS: `StockDataSourceImpl`, `lib/feature/barren/data/datasource/stock_datasource.dart`. Cubit:
`StockCubit` (`barren/presentation/cubit/stock_cubit/stock_cubit.dart`). Screen:
`BarrenStockTakingScreen` (Home → "جرد الأصناف"). Product lookup by barcode uses §2.4.
Nominal perm.: `stockTaking` + `storeSelection` (not enforced).

| Path (const) | M | Purpose | Request | Response | Class | Sens. |
|---|---|---|---|---|---|---|
| `/api/Store/GetStores` (`getStores`) | GET | Store picker (also report filter via `ReportsLookupDataSource.getStores`, cached; `StoresBloc`) | — | `List<StoreModel>` (`main_reports/shared/store/data/models/store_model.dart`): `id`, `branchID`, `branchName`, `branchEName`, `codeAndArabicName`, `debitAccID`, `creditAccID`, `acName_Debit/Credit`, `stoped`, `tel`, `loc`, … | READ_ONLY | — |
| `/api/BLI/add` (`addStockItems`) | POST | **Submit counted quantities** for a store | `AddStockItemsRequest`: `{storeCode:str, items:[{mtid:str, qty:int, barcode:str}]}` | `AddStockItemsResponse`: `success`, `message` | **WRITE** (inventory) | — |

### 2.11 Customer account statement (كشف حساب)
Screen `ClientStatementScreen`
(`lib/feature/main/customer_account_statement/presentation/screens/customer_account_statement_screen.dart`),
opened from the Home reports grid. DS dir `lib/feature/main/customer_account_statement/data/datasource/`.
Blocs under `customer_account_statement/presentation/manager/`. Nominal perm.:
`customerAccounts` / `supplierAccounts`.

| Path (const) | M | Purpose | Request | Response | DS + bloc | Class | Sens. |
|---|---|---|---|---|---|---|---|
| `/api/CustomerAccounts/main-accounts` (`mainAccounts`) | GET | Main (parent) account picker | — | `List<MainAccountModel>` (`customer_account_model.dart`): `acID`, `acCode`, `acName`, `acEName`, `parentID`, `debit`, `credit`, `balance`, `phone1`, `phone2`, `codeAndArabicName/EnglishName` | `MainAccountsDataSourceImpl.getMainAccounts` (`main_account_datasource.dart`); `MainAccountBloc` | READ_ONLY | FIN |
| `/api/CustomerAccounts/all-customers-suppliers` (`customerSuppliers`) | GET | Customer/supplier picker, all at once (no search param) | — | `List<CustomerSupplierModel>`: same keys as above | `CustomerSupplierDataSourceImpl.getCustomerSuppliers` (`customer_supplier_datasource.dart`); `CustomerSupplierBloc` | READ_ONLY | **PII + FIN** (phones, balances) |
| `/api/CustomerAccounts/report-sources` (`getCustomerAccountReportSources`) | GET | Document-source checkboxes | query `culture:'ar'` (hard-coded) | `List<CustomerAccountReportSourceModel>`: `value`, `text`, `checked` | `CustomerAccountReportSourceDataSourceImpl.getReportSources` (`customer_account_report_source_datasource.dart`); `CustomerAccountReportSourceBloc` | READ_ONLY | — |
| `/api/CustomerAccounts/report` (`customerStatementReport`) | POST (read) | **Account statement** for one account or a range | `CustomerStatementRequestModel` (`report_source_request_model.dart`): `{Request:{SelectedMainAccountDto, SelectedFromAccountDto, SelectedToAccountDto, SelectedCurrencyDto('1'), CurrencyRate('1'), FromDate, ToDate (yyyy-MM-dd), SelectedCostCenterDto, SelectedCmbBranchDto, CultureName('ar'), TxtContain, TxtNotContain, chk_PreviousBalanceChecked, chk_AllSourcesChecked, chk_ShowNotesChecked, chk_ShowQtyChecked, chk_ZeroInvoicesChecked, … ~20 chk_* flags}, SelectedReportSources:[{Value, Text, Checked}]}` | JSON **array** → `List<CustomerAccountStatementResponseModel>`: per account `acCode`, `acName`, `acEName`, `txtPhone`, `txtMail`, `txtFax`, `customerAccountsReportResultDtos[{id, date, document, billName, debit, credit, balance, notes, return, suppType, deputy, customerBranch, col_CheckNo, col_Notes, col_PayConditions, billTotalQty}]`. A Map response is read as "no data" | `CustomerStatementDataSourceImpl.getReport` (`customer_statement_report_datasource.dart`); `CustomerAccountBloc` | READ_ONLY | **PII + FIN** |

### 2.12 Entries / vouchers (السندات): receipt, payment, journal
DS: `EntriesDataSourceImpl`, `lib/feature/main/entries/data/datasources/entries_data_source.dart`.
Screen: `VoucherCreationScreen` (3rd nav tab "السندات"). Blocs in
`lib/feature/main/entries/presentation/bloc/`. Nominal perm.: `accountingEntries`.

| Path (const) | M | Purpose | Request | Response | Bloc | Class | Sens. |
|---|---|---|---|---|---|---|---|
| `/api/Entry/EtsTypes` (`getVoucherTypes`) | GET | Voucher type list (cash/check receipt, cash/check payment, …) | — | `List<VoucherTypeModel>`: `frmNum`, `arName`, `enName`, `arAbrev`, `enAberv`, `type`, `acID`, `gbr`, `rate`, `autoPosting` | `EntriesBloc` | READ_ONLY | — |
| `/api/Entry/Vouchers` (`getVouchers`) | GET | Vouchers/patterns of a type | query `vouchTypeId:int` | `List<VoucherTypeModel>` (same model) | `EntriesBloc` | READ_ONLY | — |
| `/api/Entry/EtsDetails/{frmNum}` (`getVoucherTypeDetails`) | GET | Details of one voucher type | path `frmNum:int` | `VoucherTypeModel` | `EntriesBloc` | READ_ONLY | — |
| `/api/Entry/AllAccounts` (`getAllAccounts`) | GET | Main/cash account picker | — | `List<AccountModel>`: `acID`, `acCode`, `acName`, `acEName`, `parentID`, `codeAndArabicName/EnglishName` | `MainAccountsBloc` | READ_ONLY | PII (account names) |
| `/api/Entry/FillAccountList` (`fillAccountList`) | GET | Counter-party account picker filtered by entry type and branch | query `entryType:str` (Arabic pattern name, default `'سند قبض نقدي'`), `branchId:int`, `userName?`, `limitAccessEntry:int=0`, `mainAcIDs:int=0` | `List<AccountModel>` | `FillAccountsBloc` | READ_ONLY | PII |
| `/api/Entry/AccountBalance/{acId}` (`getAccountBalance(acId)`) | GET | Balance of the selected account | path `acId:num` | `AccountBalanceModel` (`data`) | `MainAccountsBloc` | READ_ONLY | FIN |
| `/api/Entry/PostEntry` (`postEntry`) | POST | **Create a receipt/payment voucher** (built by `presentation/helpers/voucher_request_builder.dart`) | `PostEntryRequestModel`: `voucherType` (= `frmNum`), `voucherNumber:0`, `creationDateTime` ISO, `cashAcId`, `voucherValue`, `currencyId`, `currencyRate`, `isPosted:true` (**always posted**), `checkNumber?`, `checkDueDate?` ISO, `notes`, `receivedFrom`, `branchId`, `discountValue`, `entryNature` (Arabic type name), `voucherAccounts[{acId, debit, credit, currencyId, currencyRate, costCenterId, notes, acNameAr, acNameEn, …}]` + other zero fields | `PostEntryResponseModel`: `success`, `message`, `entryNumber` | `VoucherCreationBloc` | **WRITE** (posted accounting entry) | FIN |
| `/api/EntryJour/SaveJournalEntry` (`saveJournalEntry`) | POST | **Create a journal entry (قيد يومية)** | `SaveJournalEntryRequestModel`: `voucherType`, `creationDateTime` ISO, `notes`, `employeeId`, `createdBy`, `branchId`, `entryLevel`, `voucherAccounts[{acId, debit, credit, currencyId, currencyRate, costCenterId, notes, acBranchId}]` | `SaveJournalEntryResponseModel`: `success`, `message`, `entryNumber` | `JournalEntryBloc` | **WRITE** | FIN |
| `/api/EntryJour/EtsPatterns/by-voucher-type` (`getEtsPatterns`) | GET | Entry patterns by voucher type | query `vouchTypeId:int` | `List<EtsPatternModel>`: `frmNum`, `arName`, `enName`, `arAbrev`, `enAberv` | DS method exists, **no caller** | READ_ONLY | — |

### 2.13 Main reports (Home → reports grid)
Two shared classes, registered in
`lib/core/services/service_locator/main_reports/shared_reports_service_locator.dart`:
- `MainReportsDataSource`: `lib/feature/main/main_reports/shared/data/reports_data_source.dart` (report queries, all **POST but read-only**, not cached).
- `ReportsLookupDataSource`: `lib/feature/main/main_reports/shared/data/reports_lookup_data_source.dart` (dropdown lookups, GET, cached by `LookupCache` for 10 min by endpoint key; searches bypass the cache).

Nominal perm.: `AppFeature.reports` (unknownContract → allowed). None of the report
amounts pass through `PriceGuard`.

#### 2.13.a Report queries (`MainReportsDataSource`)

| Path (const) | DS method → bloc (file) | Screen | Request model + key params | Response model + key fields | Class | Sens. |
|---|---|---|---|---|---|---|
| `/api/SalMov1Reports` (`salesMovementsReport`) | `getLiveSalesReport` → `LiveSalesReportBloc` (`main_reports/live_sales_report/manager/live_sales_report_bloc/live_sales_report_bloc.dart`) | Live sales "المبيعات الحية" | `SalesMovementsReportRequest` (`live_sales_report/models/sales_movements_report_request.dart`): `fromDate`/`toDate` `yyyy-MM-dd`, `selectedCompanyBranchDtos:[str]`, `selectedDelegateDtos:[str]` (omitted when empty), `chk_AllBranchesChecked`, `chk_AllSalesManChecked`, `chk_ShowSalesManChecked`, `chk_weightChecked`, `chk_ShowByBranchCurrencyChecked`, `cultureName` | `SalesMovementsReportResponse` (`live_sales_report/models/sales_movements_report_response.dart`): `pages[{cardHeaderText, cardFooterText, sumQty, sumFinalValue, sumBliCost, sumBliCostRatio, sumProfit, sumProfitRatio, lstr_PaymentMethods, salMov1ReportResultDtos[{blNo, qty, finalValue, lblQty, lblVal}]}]` | READ_ONLY | FIN (cost/profit), PII (seller) |
| `/api/AccountMenu/GetReport` (`branchProfitReport`) | `getBranchProfitReport` → `BranchProfitBloc` (`branch_profit_report/presentation/manager/bloc/branch_profit_bloc.dart`) | Branch net profit | `BranchProfitRequestModel`: `fromDate`, `toDate`, `dailyFrom?`, `dailyTo?` (ISO), `branchIDs:[int]`, `byAccount`, `showExpenses`, `analysis`, `postedOnly`, `profitFromLastPrice`, `orderByBranch`, `groupByBranch` (all bool, default true) | `BranchProfitResponseModel`: `reportType`, `fromDate`, `toDate`, `rows[{branchCode, branchName, branchEName, totalSales, cost, costWithLastBuy, benifit, expended, otherFunds, netProfit, …}]`, `analysisRows`, `revenueLines`, `expenseLines`, totals `totalSales`, `totalCost`, `totalBenifit`, `totalExpended`, `totalNetProfit` | READ_ONLY | FIN |
| `/api/BillRevenue/report` (`getInvoiceProfitReport`) | `getInvoiceProfitReport` → `InvoiceProfitBloc` (`invoices_profit/presentation/manager/invoice_profit/invoice_profit_bloc.dart`) | Invoice profit | `BillRevenueRequestModel`: `startDate`/`endDate` `yyyy-MM-dd`, `mode` (1 analytical, 2 monthly, 3 daily, 4 weekly), `groupBy` (0 none, 1 customer, 2 date, 3 pattern), `orderBy` (0 date, 1 invoice number), `currencyID?`, `exchangeRate`, `custId?`, `parentAcId?`, `empId?`, `costCenterId?`, `branchId?`, `storeId?`, `bsrCodes:[int]`, `payTypes:[str]` (pay-way `name_PW`), `userName?`, `showZeroBillsOnly`, `filterByDiscount`, `minDiscountPercentage?`, `costFromLastBuy`, `showDisc`, `showFreeCost`, `showFreeType`, `showPrepaid`, `showRemainder`, `showTotalSalesmen`, `showCustomerBranch`, `showClientBranch`, `showTotalWeight`, `language` | `InvoiceProfitResponseModel`: `rows[{id, blNo, blDate, billName, acName, brName, total, disc, extra, final, cost, benifit, netValue, prepaid, remainder, isReturn, salesmanName, …}]`, sums `totalSum`, `finalSum`, `costSum`, `benifitSum`, `discSum`, `remainderSum`, ratios | READ_ONLY | FIN + PII (customer, salesman) |
| `/api/BillRevenue/Material-profit-report` (`materialProfitReport`) | `getItemProfitReport` → `ItemProfitBloc` (`item_profit_report/presentation/manager/item_profit_bloc.dart`) | Invoice items profit | `ItemProfitRequestModel`: `startDate` (UTC ISO), `endDate` (local ISO), `branchIds:[int]`, `payTypes:[int]`, `bsrCodes:[int]`, `priceTypeIndex`, `costTypeIndex`, `showReturn`, `showWithoutCustomer`, `showCustomerBranch`, `filterCostZero`, `filterCostEqSale`, `filterCostBigSale`, `language` | `ItemProfitResponseModel`: `branchGroups[{branchId, branchName, bills[{billId, billNumber, blDate, customerName, payWayType, items[{matId, matName, qty, price, costPrice, profit, total}]}]}]`, `totalQty`, `totalValue`, `totalCost`, `totalProfit` | READ_ONLY | FIN + PII |
| `/api/ExpendedAnalysis/report-details` (`expenseReportDetails`) | `getExpenseReport` → `ExpenseReportBloc` (`expense_analysis/presentation/manager/expense_report_bloc/expense_report_bloc.dart`) | Expense analysis | `ExpenseReportRequestModel`: `accountId:int`, `startDate`, `endDate` (ISO) | `ExpenseReportResponseModel`: `accounts[{accountName, periodValues, total}]`, `monthlyTotals`, `grandTotal` | READ_ONLY | FIN |
| `/api/RevenuesAnalysis/BuildReports` (`revenueReport`) | `getRevenueReport` → `RevenueReportBloc` (`revenue_analysis/presentation/manager/revenue_report_bloc/revenue_report_bloc.dart`) | Revenue analysis | `RevenueReportRequestModel`: `mainAcID:int`, `startDate`, `endDate` (ISO), `showDetailedCostCenter`, `coType:str`, `coEType:int` | `RevenueReportResponseModel`: `accounts[{accountName, periodValues, total}]`, `monthlyTotals`, `grandTotal` | READ_ONLY | FIN |
| `/api/MTI/GetMaterialMotion` (`itemMovementReport`) | `getItemMovementReport` → `ItemMovementBloc` (`items_movement/presentation/manager/item_movement_bloc.dart`) | Items movement | `ItemMovementRequestModel`: `startDate`, `endDate` (ISO), `materialId`, `materialIds`, `groupId`, `storeId`, `costCenterId`, `branchId`, `sources:[int]`, `sourceNames`, `unit`, `currencyIndex`, `isGroup`, `zeroValueOnly`, `showQtyPrevBalance`, `multiDb`, `dbNames`, `showSerials`, `expireDate`, `explanationItem`, `arabic`, `category`, `contains`, `notContains`, … | `ItemMovementResponseModel`: `success`, `message`, `items[{materialId, materialName, totalInQty, totalOutQty, finalBalance, avg/max/minPurchase, avg/max/minSell, rows[{date, number, billName, customer, employee, store, costCenter, qty1-3, price1-3, total1-3, isPosted, notes}]}]`. A list response maps to empty | READ_ONLY | FIN + PII |
| `/api/ProductMnu/GetGroupMotion` (`itemMovementBalanceReport`) | `getItemMovementBalanceReport` → `ItemMovementBalanceBloc` (`item_movement_balance/presentation/manager/item_movement_balance_bloc.dart`) | Items balance report | `ItemMovementBalanceRequestModel`: `arabic`, `stDate`/`enDate` `yyyy-MM-dd`, `materialId`, `groupId`, `storeId`, `costCenterId`, `deputedId`, `matType`, `unit`, `sortBy` (strings), `costType:int`, `showPrice`, `showTotal`, `groupByGroup`, `showEmpty`, `outputAtCost`, `lastPeriod`, `sources:[str]`, `extraFields:[{field,label}]` | `ItemMovementBalanceResponseModel`: `success`, `message`, `rows[{mtid, mtName, mtEName, barcode, groupID, groupName, bRasid (opening qty), matEnt (in), matOut (out), matRasid/afRasid (closing qty), bCost, matCost, afCost, bTotal, entTotal, outTotal, afTotal, isGroupHeader, level}]` | READ_ONLY | FIN (cost) |
| `/api/EtMovement/report` (`getVouchersReport`) | `getVouchersReport` → `VouchersBloc` (`receipts_and_payments_movement_report/presentation/manager/vouchers_report_bloc/vouchers_bloc.dart`) | Receipts & payments movement | `EtMovementReportRequestModel`: `{request:{startDate,endDate (yyyy-MM-dd), orderByCode, isArabic, costCenter?, employeeId?, companyBranch?, showPosted, showNotPosted, showEntryNet, checksFilter?, accountFilter?, receivedFrom?, deliveredTo?, employeeAccordingToCustomer, currencyRate}, selectedEntries:[{id:int, status:bool}]}` | `EtMovementReportResponseModel`: `data[{etNumber, etDate, etType, entryType, arName, enName, acName, coName, empName, receivedFrom, deliveredTo, chkNum, chkDate, balance, cv, rate, isPost, notes}]`, `totalReceipt`, `totalPayment`, `message` | READ_ONLY | FIN + PII |

#### 2.13.b Report lookups (`ReportsLookupDataSource`, all GET, READ_ONLY)

| Path (const) | DS method → bloc | Query | Response model (key fields) | Sens. |
|---|---|---|---|---|
| `/api/GBranch` (`getInvoiceProfitCompanyBranches`) | `getBranches` → `BranchesBloc` (`main_reports/shared/branches/...`) | — | `BranchModel`: `id`, `braCode`, `braName`, `braEName`, `braAddress`, `braTel`, `deactivated` | — |
| `/api/Currency/GetCurrencies` | `getCurrencies` → `CurrenciesBloc` | — | see §2.5 | — |
| `/api/CostCenter/GetCostCenters` (`getInvoiceProfitCostCenters`) | `getCostCenters` → `CostCentersBloc` | — | `CostCenterModel`: `coID`, `code`, `coName`, `coeName`, `parentID`, `debit`, `credit`, `total`, `isSuspended`, `resbPerson`, `tel`, … | FIN |
| `/api/Employee` (`getInvoiceProfitEmployees`) | `getEmployees` → `EmployeesBloc` | `searchText?` | `EmployeeModel`: `empId`, `empName` | PII |
| `/api/BillRevenue/customers` (`getInvoiceProfitCustomers`) | `getCustomers` → `CustomersBloc` | `search?` | `CustomerModel`: `acID`, `acCode`, `acName`, `acEName` | PII |
| `/api/BillRevenue/users` (`getInvoiceProfitUsers`) | `getUsers` → `UsersBloc` | — | `UserModel` (reports): `usId`, `fullUserName` | PII |
| `/api/PayWay/GetPayWays` | `getPayWays` → `PayWaysBloc` (invoices_profit) | — | see §2.5 | — |
| `/api/BillRevenue/bill-sources` (`getInvoiceProfitSources`) | `getBillSources` → `BillSourcesBloc` | — | `BillSourceModel`: `code`, `arName`, `latinName` | — |
| `/api/BillRevenue/parent-accounts` (`getInvoiceProfitParentAccounts`) | `getParentAccounts` → `ParentAccountsBloc` | — | `ParentAccountModel`: `acID`, `acCode`, `acName`, `acEName` | — |
| `/api/Store/GetStores` | `getStores` → `StoresBloc` | — | see §2.10 | — |
| `/api/Category/Groups` (`getGroups`) | `getGroups` → `GroupsBloc` | — | `GroupModel`: `id`, `groupID`, `groupName`, `groupEName`, `parentId`, `stopGroup`, `invisibleGroup`, … | — |
| `/api/ProductMnu/GetAllItems` (`getAllItems`) | `getProducts` → `ProductsBloc` | `search?` | `ProductModel`: `id`, `mtid`, `mtName`, `mteName`, `groupName`, `groupEName` | — |
| `/api/EtMovement/ReportSources` (`getReportSources`) | `getReportSources` → `ReportSourceBloc` | — | `ReportSourceModel`: `frmNum`, `name`, `eName`, `type` | — |
| `/api/BSR/GetMaterialGroupMotionReportSources` (`getMaterialGroupMotionReportSources`) | `getMaterialGroupMotionReportSources` → `MaterialGroupMotionReportSourceBloc` | — | `ReportSourceModel` | — |
| `/api/MTI/GetReportSources?arabic=true` (`getReportSourcesMti`) | `getMtiReportSources` → `MtiReportSourceBloc` | (query baked into the constant) | `MTIReportSourceModel`: `name`, `supposeType` | — |
| `/api/EtMovement/delegates` (`getDelegates`) | `getDelegates` → `DelegateBloc` (`live_sales_report/manager/delegate_bloc/delegate_bloc.dart`) | `search` (always sent; `''` = all delegates and the result is cached; a non-empty value bypasses the cache) | `DelegateModel`: `empId`, `empName` | PII |
| `/api/EtMovement/DeliveredTo` (`getDeliveredTo`) | `getDeliveredTo` → `DeliveredToBloc` | `search?` | `DeliveredToModel`: `name` | PII |
| `/api/EtMovement/ReceivedFrom` (`getReceivedFrom`) | `getReceivedFrom` → `ReceivedFromBloc` | `search?` | `ReceivedFromModel`: `name` | PII |
| `/api/ExpendedAnalysis/AllExpendedAccounts` (`expenseAccounts`) | `getExpenseAccounts` → `ExpenseAccountsBloc` | `search?` | `ExpenseAccountModel`: `id`, `code`, `name` | — |
| `/api/RevenuesAnalysis/AllRevenuesAccounts` (`revenueAccounts`) | `getRevenueAccounts` → `RevenueAccountsBloc` | `Search?` (capital S) | `RevenueAccountModel`: `id`, `code`, `name` | — |

### 2.14 Features with no API
- **Receipt designer** (`lib/feature/main/receipt_designer/`): templates are stored locally
  (`ReceiptTemplateStore`, Hive-backed `KeyValueStore`). No endpoint.
- **Printing**: local only (see §2.6).
- **Employee affairs** (`EmployeeAffairsScreen`): placeholder `AppEmptyView`. No endpoint.
- **Support / FAQ** (`feature/main/support`): static data + WhatsApp deep links (`https://wa.me/...`).
- **Settings**: language/logout are local. "Reset activation" calls `Device/DeviceDeactivate` (§2.1).
- **Shifts / cash drawer / daily close**: not implemented, no endpoint.
- **Purchases / returns UI**: no dedicated screens. Returns are invoices whose
  pattern has `supposeType = 3` (sales return), created through the same
  `PostInvoice` flow if the branch offers such a pattern (unverified; the client does
  not filter patterns by `supposeType`).

---

## 3. Dead / duplicated / inconsistent / undocumented endpoints

### 3.1 Constants never referenced (42), legacy e-commerce app leftovers
`register` (`/api/Customer/AddCustomer`), `getAllCustomersByName`
(`/api/Accounts/GetAllCustomersAccountByName`), `productDetails`, `addToBasket`,
`deleteOneItemFromBasket`, `getCustomerBasket`, `addOrder`, `getOrdersDetails`,
`addNewAddress`, `addFavorite`, `deleteFavorite`, `getFavorite`, `getPreviousOrders`,
`deleteAccount`, `privacyAndPlo`, `savedAddresses`, `deleteAddress`, `changePassword`,
`aboutUS`, `sendVerificationCode`, `newsMarquee`, `updateUser`, `offerOne`…`offerFive`,
`allOffer`, `bannerTwo`, `bannerThree`, `previousTrackingOrdersByPhone`,
`customerIsActive`, `updateProfileData`, `profileData`, `previousOrdersItem()`,
`couponsDiscountCode()`, `bannerProductByIdImage()`, plus ERP ones:
`searchProductByBarcode` (`/api/Product/SearchProductByBarcode`, superseded by
`productByBarcode`), `getPurchasesTypes` (`/api/InvoiceSetting/GetPurchasesTypes`),
`getInvoicePatterns` (`/api/InvoiceSetting/GetAllTypes`, superseded by
`getInvoiceSettingByBranch`), `getQuotePatterns` (`/api/InvoicePattern/GetQuoteByBranch`),
`getVoucherById` (`/api/Entry/GetVoucherById`).
`AddToBasketRequest/Response` (`basket/models/add_to_basket_model.dart`) is also dead.

### 3.2 Wired but unreachable from the UI
- `getEtsPatterns`: DS method with no caller.
- `getInvoices`, `deleteInvoice`: only `InvoicesTab`, which no navigation references.
- `getReport` (`/api/Reports`): only `ReportsTab` / `ItemsBalanceReportScreen`, not navigable.
- Invoice collection (7 endpoints, §2.8): `InvoiceCollectionScreen` is not navigable.
- `getAreas`, `getAreaByGovernorateId`, `governorates`: `AddressStepWidget` is unused and `GovernoratesBloc` is never consumed.

### 3.3 Malformed / odd constants
- `sendVerificationCode = "اااا"`: placeholder, not a path.
- `updateUser = "/user/update"`: no `/api` prefix.
- `bannerProductByIdImage` ends with a stray `'` inside the URL (`...CustomerID=$customerPhone'`).
- Several constants interpolate `customerPhone` at class-load time. In
  `lib/core/constant/constants.dart`, `customerPhone` is actually the **user id**, and
  it is frozen at first access.
- Missing leading `/`: `getReceiptsVouchersTypesByBranch`, `invoiceCollecting`,
  `getAllSalesInvoicesByCustomerId`, `getSalesInvoiceByNumber`,
  `getSalesInvoiceByCustomerName`, `updateInvoiceCollecting`, `getReceiptsVouchersTypes`.
  The DS prepends `/` by hand.
- `getReportSourcesMti` embeds `?arabic=true` in the constant (language not following the UI).
- `baseUrl` is a mutable `static String` with a hard-coded tenant IP ("mazyad"). The
  `getIt<HiveServiceImpl>().getBaseUrl()` fallback is commented out in the constant.
- `customerStatementReport` is duplicated as a commented line.
- `deleteInvoice` uses HTTP DELETE on a `/Delete/{id}` verb-style path.

### 3.4 Misleading naming
- `getInvoiceProfit*` constants (`/api/GBranch`, `/api/Employee`,
  `/api/CostCenter/GetCostCenters`, …) are generic lookups shared by **all** reports.
- Two branch endpoints: `/api/GBranch` (reports; not user-filtered client-side) vs
  `/api/GBranch/GetCompanyBranchesByUserIDV2` (POS; user-scoped by JWT). Whether
  `/api/GBranch` is user-scoped on the server is **unverified**.
- `/api/Category/GetSubCategory` is called with params (`Parent`, `GBranchID`) by
  new-invoice and **without** params by the Sales tab.
- Translation key `parent_account` is rendered as "مركز التكلفة" (cost center) in `ar.json`.

### 3.5 Duplicated wrappers / models
- `getPayWays`: 4 wrappers with 3 different models (`basket/models/pay_way_model.dart`,
  `main_reports/invoices_profit/data/models/pay_way_model.dart`, `PaymentWayModel` with
  **PascalCase** keys `Code_PW/Name_PW/EName_PW`, while the other models read camelCase
  `code_PW/name_PW`). Since `GenericDataSource` maps keys case-sensitively, one of the
  two families probably reads empty values. Which casing the server actually returns
  is unverified.
- `getCurrencies`: 3 wrappers / 3 shapes. `getStores`: 2 wrappers (`StockDataSource`,
  `ReportsLookupDataSource`).
- Two `VoucherTypeModel` classes (`entries/data/models/voucher_model.dart` and
  `voucher_byId_model.dart`) plus a third in `voucher_type_model.dart` (`acId` vs `acID`).

### 3.6 Contract inconsistencies worth knowing
- Key casing differs: invoice **create** uses camelCase, invoice **edit** PascalCase,
  invoice collection PascalCase, customer statement PascalCase with `chk_*`.
- Date formats differ per endpoint (§1.7). Item profit mixes a UTC start with a local end.
- `getCustomersAccountToEmployee` comment says `SearchKey`; the code sends `search`.
- `getProductsByCategory` ignores its `branchId` argument.
- `editInvoice` / `updateInvoiceCollecting` go through `updateData<String>`, which
  discards the body (returns `redirect_url` or `""`). `editCollection` then
  `jsonDecode`s that string, which will fail.
- `Accept-Language` is hard-coded `ar`. `customer report-sources` hard-codes
  `culture=ar` and the statement request `cultureName='ar'`.
- `GET Device/DeviceDeactivate` changes state through a GET.
- GETs are auto-retried twice (5 s apart). A failing lookup can take ~10 s+ to surface.
- Home "Costs"/"Net profit" are derived from `suppliersBalance` (§2.3).
- `fetchData` turns parse errors into empty lists silently.
