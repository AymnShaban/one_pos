import 'package:flutter/material.dart';

import 'chat/chat_chrome.dart';

class AssistantSuggestions {
  const AssistantSuggestions._();

  static const int max = 6;

  static const List<(String tool, String key, IconData icon)> _byTool = [
    (
      'get_today_invoices',
      'ai_assistant.suggestion_today_sales',
      Icons.bar_chart_rounded,
    ),
    (
      'print_report',
      'ai_assistant.suggestion_print_sales',
      Icons.print_rounded,
    ),
    (
      'open_screen',
      'ai_assistant.suggestion_open_report',
      Icons.open_in_new_rounded,
    ),
    (
      'get_company_info',
      'ai_assistant.suggestion_company',
      Icons.support_agent_rounded,
    ),
    (
      'get_today_invoices',
      'ai_assistant.suggestion_today_sales',
      Icons.bar_chart_rounded,
    ),
    (
      'get_top_selling_items',
      'ai_assistant.suggestion_top_selling',
      Icons.trending_up_rounded,
    ),
    (
      'get_low_stock_items',
      'ai_assistant.suggestion_low_stock',
      Icons.inventory_2_outlined,
    ),
    (
      'get_today_invoices',
      'ai_assistant.suggestion_today_invoices',
      Icons.receipt_long_outlined,
    ),
    (
      'get_sales_report',
      'ai_assistant.suggestion_sales_period',
      Icons.calendar_month_outlined,
    ),
    (
      'get_branch_profit',
      'ai_assistant.suggestion_month_profit',
      Icons.account_balance_outlined,
    ),
    (
      'get_cash_movements',
      'ai_assistant.suggestion_cash',
      Icons.account_balance_wallet_outlined,
    ),
    (
      'get_sales_overview',
      'ai_assistant.suggestion_sales_overview',
      Icons.insights_outlined,
    ),
    (
      'search_products',
      'ai_assistant.suggestion_find_product',
      Icons.search_rounded,
    ),
  ];

  static List<AssistantSuggestion> forTools(Iterable<String> toolNames) {
    final allowed = toolNames.toSet();
    final seen = <String>{};
    return [
      for (final (tool, key, icon) in _byTool)
        if (allowed.contains(tool) && seen.add(key))
          AssistantSuggestion(labelKey: key, icon: icon),
    ].take(max).toList();
  }

  static List<String> keysFor(Iterable<String> toolNames) => [
    for (final s in forTools(toolNames)) s.labelKey,
  ];
}
