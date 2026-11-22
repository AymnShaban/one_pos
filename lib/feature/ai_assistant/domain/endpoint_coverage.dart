/// Endpoint → assistant coverage: THE registry the coverage test checks
/// against `docs/API_MAP.md` and the real tool catalog.
///
/// Rule: every READ_ONLY endpoint has at least one tool OR an exclusion
/// reason; every WRITE / DESTRUCTIVE endpoint has no tool (v1 is read-only).
library;

enum EndpointClass { readOnly, write, destructive }

class EndpointCoverage {
  const EndpointCoverage(
    this.cls, {
    this.tools = const [],
    this.excludedBecause,
  });

  final EndpointClass cls;

  /// Tools that call this endpoint (through its existing datasource).
  final List<String> tools;

  /// Why a READ_ONLY endpoint is intentionally not a tool.
  final String? excludedBecause;
}

const _ro = EndpointClass.readOnly;

/// Reasons reused by several rows.
const String _writeHelper =
    'configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data';
const String _filterLookup =
    'internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists';

const Map<String, EndpointCoverage> endpointCoverage = {
  // ── activation & auth ──
  'Device/GetDeviceConfig': EndpointCoverage(EndpointClass.write),
  'Device/CheckDeviceActivate': EndpointCoverage(
    _ro,
    excludedBecause:
        'activation-server technical check (device licence), not business data',
  ),
  'Device/DeviceDeactivate': EndpointCoverage(EndpointClass.destructive),
  '/api/Auth/login': EndpointCoverage(
    _ro,
    excludedBecause:
        'authentication with credentials — never exposed to a model',
  ),
  '/api/Areas': EndpointCoverage(
    _ro,
    excludedBecause:
        'address lookup of an unreachable registration widget (dead UI)',
  ),
  '/api/Areas/GetAreaByGovernorateId': EndpointCoverage(
    _ro,
    excludedBecause:
        'address lookup of an unreachable registration widget (dead UI)',
  ),
  '/api/Governorates': EndpointCoverage(
    _ro,
    excludedBecause:
        'address lookup of an unreachable registration widget (dead UI)',
  ),
  // ── home dashboard ──
  '/api/Dashboard/balances': EndpointCoverage(
    _ro,
    tools: ['get_sales_overview', 'get_cash_movements'],
  ),
  '/api/BLI/GetTodayBills': EndpointCoverage(
    _ro,
    tools: ['get_today_invoices'],
  ),
  '/api/MTI/GetLowStockItems': EndpointCoverage(
    _ro,
    tools: ['get_low_stock_items'],
  ),
  '/api/MTI/GetTopSellingItems': EndpointCoverage(
    _ro,
    tools: ['get_top_selling_items'],
  ),
  // ── POS catalogue ──
  '/api/Category/GetMainCategory': EndpointCoverage(
    _ro,
    tools: ['get_store_setup'],
  ),
  '/api/Category/GetSubCategory': EndpointCoverage(
    _ro,
    excludedBecause:
        'POS browsing lookup (needs parent/branch ids); categories are covered by get_store_setup',
  ),
  '/api/Product/GetByCategory': EndpointCoverage(
    _ro,
    excludedBecause:
        'POS paging by category + customer account id; duplicate of search_products',
  ),
  '/api/Product/GetProductsByPatternIdAndGroupIdV1': EndpointCoverage(
    _ro,
    excludedBecause:
        'POS grid by pattern/group ids; duplicate of search_products',
  ),
  '/api/Product/GetAllProductsByFilterToAllGroups': EndpointCoverage(
    _ro,
    tools: ['search_products'],
  ),
  '/api/Product/by-barcode/{barcode}': EndpointCoverage(
    _ro,
    tools: ['search_products'],
  ),
  // ── invoice setup ──
  '/api/GBranch/GetCompanyBranchesByUserIDV2': EndpointCoverage(
    _ro,
    tools: ['get_sales_report', 'get_store_setup'],
  ),
  '/api/BSR/GetInvoiceSettingByBranchID': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  '/api/Currency/GetCurrencies': EndpointCoverage(
    _ro,
    tools: ['get_store_setup', 'get_invoices_profit'],
  ),
  '/api/PayWay/GetPayWays': EndpointCoverage(_ro, tools: ['get_store_setup']),
  // ── sales invoice ──
  '/api/SalesInvoice/PostInvoice': EndpointCoverage(EndpointClass.write),
  '/api/SalesInvoice/GetLastInvoiceByInvoiceID': EndpointCoverage(
    _ro,
    excludedBecause:
        'next-number preview used while creating an invoice (WRITE flow helper)',
  ),
  '/api/SalesInvoice/Edit': EndpointCoverage(EndpointClass.write),
  '/api/SalesInvoice/GetInvoiceForEdit': EndpointCoverage(
    _ro,
    tools: ['get_invoice_details'],
  ),
  // ── customers ──
  '/api/ACI/GetCustomersAccountToEmployee': EndpointCoverage(
    _ro,
    tools: ['search_customers'],
  ),
  // ── invoice collection ──
  'api/Voucher/InvoiceCollecting': EndpointCoverage(EndpointClass.write),
  'api/Voucher/UpdateInvoiceCollecting': EndpointCoverage(EndpointClass.write),
  'api/VoucherSettings/GetReceiptsVouchersTypes': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  'api/VoucherSettings/GetReceiptsVouchersTypesByBranchID': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  'api/SalesInvoice/GetSalesInvoiceByNumber': EndpointCoverage(
    _ro,
    tools: ['get_invoice_details'],
  ),
  'api/SalesInvoice/GetSalesInvoiceByCustomerName': EndpointCoverage(
    _ro,
    tools: ['get_customer_invoices'],
  ),
  'api/SalesInvoice/GetAllSalesInvoicesByCustomerID': EndpointCoverage(
    _ro,
    excludedBecause:
        'needs an internal customer id; the same data by name is get_customer_invoices',
  ),
  // ── legacy / orphaned ──
  '/api/Invoices': EndpointCoverage(
    _ro,
    excludedBecause:
        'legacy invoices list; its screen is unreachable and the contract is unverified',
  ),
  '/api/Invoices/Delete/{id}': EndpointCoverage(EndpointClass.destructive),
  '/api/Reports': EndpointCoverage(
    _ro,
    excludedBecause:
        'legacy summary report; its screen is unreachable and the contract is unverified',
  ),
  // ── stock ──
  '/api/BLI/add': EndpointCoverage(EndpointClass.write),
  '/api/Store/GetStores': EndpointCoverage(_ro, tools: ['get_store_setup']),
  // ── customer statement ──
  '/api/CustomerAccounts/main-accounts': EndpointCoverage(
    _ro,
    excludedBecause:
        'account-tree picker for statement filters (internal lookup)',
  ),
  '/api/CustomerAccounts/all-customers-suppliers': EndpointCoverage(
    _ro,
    tools: ['get_customer_statement', 'get_customer_balances'],
  ),
  '/api/CustomerAccounts/report-sources': EndpointCoverage(
    _ro,
    tools: ['get_customer_statement'],
  ),
  '/api/CustomerAccounts/report': EndpointCoverage(
    _ro,
    tools: ['get_customer_statement'],
  ),
  // ── entries / vouchers ──
  '/api/Entry/EtsTypes': EndpointCoverage(_ro, excludedBecause: _writeHelper),
  '/api/Entry/Vouchers': EndpointCoverage(_ro, excludedBecause: _writeHelper),
  '/api/Entry/EtsDetails/{frmNum}': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  '/api/Entry/AllAccounts': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  '/api/Entry/FillAccountList': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  '/api/Entry/AccountBalance/{acId}': EndpointCoverage(
    _ro,
    excludedBecause:
        'needs an internal account id; balances are covered by search_customers / get_customer_balances / get_customer_statement',
  ),
  '/api/Entry/PostEntry': EndpointCoverage(EndpointClass.write),
  '/api/EntryJour/SaveJournalEntry': EndpointCoverage(EndpointClass.write),
  '/api/EntryJour/EtsPatterns/by-voucher-type': EndpointCoverage(
    _ro,
    excludedBecause: _writeHelper,
  ),
  // ── main reports ──
  '/api/SalMov1Reports': EndpointCoverage(_ro, tools: ['get_sales_report']),
  '/api/AccountMenu/GetReport': EndpointCoverage(
    _ro,
    tools: ['get_branch_profit'],
  ),
  '/api/BillRevenue/report': EndpointCoverage(
    _ro,
    tools: ['get_invoices_profit'],
  ),
  '/api/BillRevenue/Material-profit-report': EndpointCoverage(
    _ro,
    tools: ['get_items_profit'],
  ),
  '/api/ExpendedAnalysis/report-details': EndpointCoverage(
    _ro,
    tools: ['get_expenses_summary'],
  ),
  '/api/RevenuesAnalysis/BuildReports': EndpointCoverage(
    _ro,
    tools: ['get_revenues_summary'],
  ),
  '/api/MTI/GetMaterialMotion': EndpointCoverage(
    _ro,
    tools: ['get_item_movement'],
  ),
  '/api/ProductMnu/GetGroupMotion': EndpointCoverage(
    _ro,
    tools: ['get_stock_balance'],
  ),
  '/api/EtMovement/report': EndpointCoverage(
    _ro,
    tools: ['get_cash_movements'],
  ),
  // ── report lookups (ReportsLookupDataSource) ──
  '/api/GBranch': EndpointCoverage(
    _ro,
    tools: ['get_branch_profit', 'get_items_profit'],
  ),
  '/api/CostCenter/GetCostCenters': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/Employee': EndpointCoverage(_ro, excludedBecause: _filterLookup),
  '/api/BillRevenue/customers': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/BillRevenue/users': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/BillRevenue/bill-sources': EndpointCoverage(
    _ro,
    tools: ['get_invoices_profit'],
  ),
  '/api/BillRevenue/parent-accounts': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/Category/Groups': EndpointCoverage(_ro, excludedBecause: _filterLookup),
  '/api/ProductMnu/GetAllItems': EndpointCoverage(
    _ro,
    tools: ['get_item_movement', 'get_stock_balance'],
  ),
  '/api/EtMovement/ReportSources': EndpointCoverage(
    _ro,
    tools: ['get_cash_movements'],
  ),
  '/api/BSR/GetMaterialGroupMotionReportSources': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/MTI/GetReportSources?arabic=true': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/EtMovement/delegates': EndpointCoverage(
    _ro,
    tools: ['get_sales_report'],
  ),
  '/api/EtMovement/DeliveredTo': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/EtMovement/ReceivedFrom': EndpointCoverage(
    _ro,
    excludedBecause: _filterLookup,
  ),
  '/api/ExpendedAnalysis/AllExpendedAccounts': EndpointCoverage(
    _ro,
    tools: ['get_expenses_summary'],
  ),
  '/api/RevenuesAnalysis/AllRevenuesAccounts': EndpointCoverage(
    _ro,
    tools: ['get_revenues_summary'],
  ),
};
