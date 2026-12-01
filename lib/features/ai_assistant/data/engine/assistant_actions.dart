import 'dart:async';

enum AssistantDestination {
  home('home', 'nav_home'),
  pos('pos', 'home.pos'),
  entries('entries', 'nav_entries'),
  employeeAffairs('employee_affairs', 'employee_affairs.title'),
  settings('settings', 'nav_settings'),
  liveSalesReport('live_sales_report', 'home.live_sales'),
  branchProfitReport('branch_profit_report', 'home.branch_profit'),
  invoiceProfitReport('invoice_profit_report', 'home.invoice_profit'),
  invoiceItemsProfitReport(
    'invoice_items_profit_report',
    'home.invoice_items_profit',
  ),
  revenueAnalysis('revenue_analysis', 'home.revenue_analysis'),
  expenseAnalysis('expense_analysis', 'home.expenses_analysis'),
  itemsMovementReport('items_movement_report', 'home.items_movement'),
  vouchersMovementReport('vouchers_movement_report', 'home.vouchers_movement'),
  inventory('inventory', 'home.items_inventory'),
  itemsBalanceReport('items_balance_report', 'home.items_balance_report'),
  accountStatement('account_statement', 'home.account_statement'),
  support('support', 'settings.support'),
  faq('faq', 'settings.faq');

  const AssistantDestination(this.id, this.titleKey);

  final String id;

  final String titleKey;

  static List<String> get ids => [for (final d in values) d.id];

  static AssistantDestination? byId(String? id) {
    for (final d in values) {
      if (d.id == id) return d;
    }
    return null;
  }
}

enum SensitiveActionKind { logout, deactivateDevice }

class SensitiveActionRequest {
  const SensitiveActionRequest({
    required this.kind,
    required this.titleKey,
    required this.messageKey,
    required this.confirmKey,
  });

  final SensitiveActionKind kind;

  final String titleKey;

  final String messageKey;

  final String confirmKey;

  static const SensitiveActionRequest logout = SensitiveActionRequest(
    kind: SensitiveActionKind.logout,
    titleKey: 'ai_assistant.confirm.logout_title',
    messageKey: 'ai_assistant.confirm.logout_message',
    confirmKey: 'ai_assistant.confirm.logout_action',
  );

  static const SensitiveActionRequest deactivateDevice = SensitiveActionRequest(
    kind: SensitiveActionKind.deactivateDevice,
    titleKey: 'ai_assistant.confirm.deactivate_title',
    messageKey: 'ai_assistant.confirm.deactivate_message',
    confirmKey: 'ai_assistant.confirm.deactivate_action',
  );
}

enum ActionOutcome { done, cancelled, failed, unavailable }

class ReportPrintRequest {
  const ReportPrintRequest({
    required this.reportId,
    required this.from,
    required this.to,
    required this.payload,
    required this.branchNames,
  });

  final String reportId;

  final DateTime from;

  final DateTime to;

  final Object payload;

  final List<String> branchNames;
}

abstract interface class AssistantActionPort {
  Future<bool> confirm(SensitiveActionRequest request);

  Future<ActionOutcome> navigate(AssistantDestination destination);

  Future<ActionOutcome> printReport(ReportPrintRequest request);

  Future<ActionOutcome> perform(SensitiveActionKind kind);
}

abstract interface class ConfirmableTool {
  SensitiveActionRequest confirmationFor(Map<String, Object?> args);
}

abstract interface class AppActionTool {}
