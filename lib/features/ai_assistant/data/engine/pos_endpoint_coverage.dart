import 'endpoint_coverage_model.dart';

const _ro = EndpointClass.readOnly;

const Map<String, EndpointCoverage> posEndpointCoverage = {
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
  '/api/GBranch/GetCompanyBranchesByUserIDV2': EndpointCoverage(
    _ro,
    tools: ['get_sales_report', 'get_store_setup'],
  ),
  '/api/BSR/GetInvoiceSettingByBranchID': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  '/api/Currency/GetCurrencies': EndpointCoverage(
    _ro,
    tools: ['get_store_setup', 'get_invoices_profit'],
  ),
  '/api/PayWay/GetPayWays': EndpointCoverage(_ro, tools: ['get_store_setup']),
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
  '/api/ACI/GetCustomersAccountToEmployee': EndpointCoverage(
    _ro,
    tools: ['search_customers'],
  ),
  'api/Voucher/InvoiceCollecting': EndpointCoverage(EndpointClass.write),
  'api/Voucher/UpdateInvoiceCollecting': EndpointCoverage(EndpointClass.write),
  'api/VoucherSettings/GetReceiptsVouchersTypes': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  'api/VoucherSettings/GetReceiptsVouchersTypesByBranchID': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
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
  '/api/Invoices': EndpointCoverage(
    _ro,
    excludedBecause:
        'legacy invoices list; its screen is unreachable and the contract is unverified',
  ),
  '/api/Invoices/Delete/{id}': EndpointCoverage(EndpointClass.destructive),
};
