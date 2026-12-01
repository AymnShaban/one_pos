part of '../../document_printing_imports.dart';

enum PrintableDocumentType {
  vouchersMovementReport(
    key: 'vouchers_movement_report',
    titleKey: 'receipts_and_payments_movement',
  ),
  liveSalesReport(
    key: 'live_sales_report',
    titleKey: 'live_sales_report.title',
  ),
  branchProfitReport(
    key: 'branch_profit_report',
    titleKey: 'branch_profit.title',
  ),
  invoiceProfitReport(
    key: 'invoice_profit_report',
    titleKey: 'invoice_profits',
  ),
  itemProfitReport(key: 'item_profit_report', titleKey: 'item_profit_report'),
  revenueAnalysisReport(
    key: 'revenue_analysis_report',
    titleKey: 'revenue_analysis',
  ),
  expenseAnalysisReport(
    key: 'expense_analysis_report',
    titleKey: 'expense_analysis',
  ),
  itemsMovementReport(
    key: 'items_movement_report',
    titleKey: 'item_movement_report',
  ),
  itemBalanceReport(
    key: 'item_balance_report',
    titleKey: 'item_movement_balance_report',
  ),
  accountStatementReport(
    key: 'account_statement_report',
    titleKey: 'client_statement',
  ),
  receiptVoucher(key: 'receipt_voucher', titleKey: 'receipt_vouchers'),
  paymentVoucher(key: 'payment_voucher', titleKey: 'payment_vouchers');

  const PrintableDocumentType({required this.key, required this.titleKey});

  final String key;

  final String titleKey;

  static PrintableDocumentType? fromKey(String? key) =>
      values.where((t) => t.key == key).firstOrNull;
}
