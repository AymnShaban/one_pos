class EndPoints {
  static const String baseUrl = "http://78.89.159.126:9494/TheOneERPAPI";
  static const String logIn = '/api/Auth/login';

  static const String getDashboardBalances = '/api/Dashboard/balances';

  static const String salesMovementsReport = '/api/SalMov1Reports';

  static const String register = "/api/Customer/AddCustomer";
  static const String getAllCustomersByName =
      '/api/Accounts/GetAllCustomersAccountByName';
  static const String getCustomersAccountToEmployee =
      '/api/ACI/GetCustomersAccountToEmployee';

  static String productDetails = "/api/Product/GetProductById";
  static String addToBasket = "/api/Product/AddSalesBasket";
  static String deleteOneItemFromBasket = "/api/Product/DeleteSalesBasket";
  static String getCustomerBasket = "/api/Product/GetCustomerSalesBasket";
  static String addOrder = "/api/Order";
  static String getOrdersDetails = "/api/Order/GetOrderProductsByCustomerID";

  static const String addNewAddress = "/api/Customer/AddCustomerAddress";
  static const String addFavorite = "/api/Customer/AddCustomerProduct";

  static const String deleteFavorite = "/api/Customer/DeleteCustomerProduct";
  static const String getFavorite = "/api/Customer/GetCustomerProducts";
  static const String getPreviousOrders = "/api/Order/GetOrdersByCustomerID";
  static String deleteAccount = "/api/Customer/DeleteCustomerByCustomerID";
  static const String privacyAndPlo = "/api/Privacy";
  static const String savedAddresses = "/api/Customers/GetCustomerAddress";
  static const String deleteAddress = "/api/Customer/DeleteCustomerAddress";
  static String changePassword = "/api/Customer/ChangePassword";
  static const String aboutUS = "/api/AboutUs";

  static const String sendVerificationCode = "اااا";

  static String newsMarquee = "/api/News";

  static String getAreas = "/api/Areas";
  static String getAreaByGovernorateId = "/api/Areas/GetAreaByGovernorateId";

  static const String updateUser = "/user/update";
  static const String governorates = "/api/Governorates";

  static String offerOne = "/api/Offer1";
  static String offerTwo = "/api/Offer2";
  static String offerThree = "/api/Offer3";
  static String offerFour = "/api/Offer4";
  static String offerFive = "/api/Offer5";
  static String allOffer = "/api/Offers";

  static String bannerTwo = "/api/Baner2";
  static String bannerThree = "/api/Baner3";

  static const String getInvoices = "/api/Invoices";
  static const String deleteInvoice = "/api/Invoices/Delete";

  static const String getReport = "/api/Reports";

  static const String getMainCategory = '/api/Category/GetMainCategory';
  static const String getSubCategory = '/api/Category/GetSubCategory';
  static const String getProductsByCategory = '/api/Product/GetByCategory';
  static String subCategoryProducts =
      "/api/Product/GetProductsByPatternIdAndGroupIdV1";

  static const String searchProducts =
      '/api/Product/GetAllProductsByFilterToAllGroups';
  static const String searchProductByBarcode =
      '/api/Product/SearchProductByBarcode';
  static const String productByBarcode = '/api/Product/by-barcode/';
  static const String getLastInvoiceByPattern =
      '/api/SalesInvoice/GetLastInvoiceByInvoiceID';
  static const String createSalesInvoice = '/api/SalesInvoice/PostInvoice';
  static const String getInvoiceForEdit = '/api/SalesInvoice/GetInvoiceForEdit';
  static const String editSalesInvoice = '/api/SalesInvoice/Edit';
  static const String getPayWays = '/api/PayWay/GetPayWays';
  static const String getPurchasesTypes =
      '/api/InvoiceSetting/GetPurchasesTypes';

  static const String getInvoicePatterns = '/api/InvoiceSetting/GetAllTypes';
  static const String getInvoiceSettingByBranch =
      '/api/BSR/GetInvoiceSettingByBranchID';
  static const String getQuotePatterns = '/api/InvoicePattern/GetQuoteByBranch';
  static const String getCurrencies = '/api/Currency/GetCurrencies';

  static const String getReceiptsVouchersTypesByBranch =
      'api/VoucherSettings/GetReceiptsVouchersTypesByBranchID';

  static const String getCompanyBranchesByUser =
      '/api/GBranch/GetCompanyBranchesByUserIDV2';

  static const String invoiceCollecting = 'api/Voucher/InvoiceCollecting';
  static const String getAllSalesInvoicesByCustomerId =
      'api/SalesInvoice/GetAllSalesInvoicesByCustomerID';
  static const String getSalesInvoiceByNumber =
      'api/SalesInvoice/GetSalesInvoiceByNumber';
  static const String getSalesInvoiceByCustomerName =
      'api/SalesInvoice/GetSalesInvoiceByCustomerName';

  static const String updateInvoiceCollecting =
      'api/Voucher/UpdateInvoiceCollecting';
  static const String getReceiptsVouchersTypes =
      'api/VoucherSettings/GetReceiptsVouchersTypes';

  static const String getDelegates = '/api/EtMovement/delegates';

  static const String getInvoiceProfitParentAccounts =
      "/api/BillRevenue/parent-accounts";

  static const String getInvoiceProfitCustomers = "/api/BillRevenue/customers";

  static const String getInvoiceProfitEmployees = "/api/Employee";

  static const String getInvoiceProfitCostCenters =
      "/api/CostCenter/GetCostCenters";

  static const String getInvoiceProfitUsers = "/api/BillRevenue/users";

  static const String getInvoiceProfitCompanyBranches = "/api/GBranch";

  static const String getInvoiceProfitSources = "/api/BillRevenue/bill-sources";

  static const String getInvoiceProfitReport = "/api/BillRevenue/report";

  static const String expenseAccounts =
      '/api/ExpendedAnalysis/AllExpendedAccounts';
  static const String expenseReportDetails =
      '/api/ExpendedAnalysis/report-details';
  static const String revenueAccounts =
      '/api/RevenuesAnalysis/AllRevenuesAccounts';
  static const String revenueReport = '/api/RevenuesAnalysis/BuildReports';

  static const String materialProfitReport =
      '/api/BillRevenue/Material-profit-report';

  static const String getDeliveredTo = '/api/EtMovement/DeliveredTo';
  static const String getReportSources = '/api/EtMovement/ReportSources';
  static const String getReceivedFrom = '/api/EtMovement/ReceivedFrom';
  static const String getVouchersReport = '/api/EtMovement/report';
  static const String getDailyOperation = '/api/BLI/GetTodayBills';
  static const String getLowStockItems = '/api/MTI/GetLowStockItems';
  static const String getTopSellingItems = '/api/MTI/GetTopSellingItems';

  static const String mainAccounts = '/api/CustomerAccounts/main-accounts';
  static const String customerSuppliers =
      '/api/CustomerAccounts/all-customers-suppliers';
  static const String customerStatementReport = '/api/CustomerAccounts/report';
  static const String getCustomerAccountReportSources =
      '/api/CustomerAccounts/report-sources';

  static const String branchProfitReport = '/api/AccountMenu/GetReport';

  static const String getAllItems = '/api/ProductMnu/GetAllItems';
  static const String getGroups = '/api/Category/Groups';
  static const String getStores = '/api/Store/GetStores';
  static const addStockItems = '/api/BLI/add';
  static const String getReportSourcesMti =
      '/api/MTI/GetReportSources?arabic=true';
  static const String itemMovementReport = '/api/MTI/GetMaterialMotion';

  static const String itemMovementBalanceReport =
      '/api/ProductMnu/GetGroupMotion';
  static const String getMaterialGroupMotionReportSources =
      '/api/BSR/GetMaterialGroupMotionReportSources';

  static const String getVoucherTypes = '/api/Entry/EtsTypes';

  static const String getAllAccounts = '/api/Entry/AllAccounts';
  static const String fillAccountList = '/api/Entry/FillAccountList';

  static const String getVoucherTypeDetails = '/api/Entry/EtsDetails';

  static const String getVouchers = '/api/Entry/Vouchers';

  static const String getVoucherById = '/api/Entry/GetVoucherById';

  static const String postEntry = '/api/Entry/PostEntry';

  static const String saveJournalEntry = '/api/EntryJour/SaveJournalEntry';

  static const String getEtsPatterns =
      '/api/EntryJour/EtsPatterns/by-voucher-type';
  static String getAccountBalance({required num acId}) =>
      '/api/Entry/AccountBalance/$acId';
}
