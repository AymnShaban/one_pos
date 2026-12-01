import 'endpoint_coverage_model.dart';

const _ro = EndpointClass.readOnly;

const Map<String, EndpointCoverage> reportEndpointCoverage = {
  '/api/Reports': EndpointCoverage(
    _ro,
    excludedBecause:
        'legacy summary report; its screen is unreachable and the contract is unverified',
  ),
  '/api/BLI/add': EndpointCoverage(EndpointClass.write),
  '/api/Store/GetStores': EndpointCoverage(_ro, tools: ['get_store_setup']),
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
  '/api/Entry/EtsTypes': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  '/api/Entry/Vouchers': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  '/api/Entry/EtsDetails/{frmNum}': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  '/api/Entry/AllAccounts': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
  ),
  '/api/Entry/FillAccountList': EndpointCoverage(
    _ro,
    excludedBecause: endpointWriteHelperReason,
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
    excludedBecause: endpointWriteHelperReason,
  ),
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
  '/api/GBranch': EndpointCoverage(
    _ro,
    tools: ['get_branch_profit', 'get_items_profit'],
  ),
  '/api/CostCenter/GetCostCenters': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/Employee': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/BillRevenue/customers': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/BillRevenue/users': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/BillRevenue/bill-sources': EndpointCoverage(
    _ro,
    tools: ['get_invoices_profit'],
  ),
  '/api/BillRevenue/parent-accounts': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/Category/Groups': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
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
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/MTI/GetReportSources?arabic=true': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/EtMovement/delegates': EndpointCoverage(
    _ro,
    tools: ['get_sales_report'],
  ),
  '/api/EtMovement/DeliveredTo': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
  ),
  '/api/EtMovement/ReceivedFrom': EndpointCoverage(
    _ro,
    excludedBecause: endpointFilterLookupReason,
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
