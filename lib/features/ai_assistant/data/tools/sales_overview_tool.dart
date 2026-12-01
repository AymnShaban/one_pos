import '../../../home/home_imports.dart' show DashboardDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

class SalesOverviewTool implements AssistantTool {
  SalesOverviewTool(this._ds, this._currency);
  final DashboardDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_sales_overview';

  @override
  String get description =>
      'Sales totals shown on the Home dashboard: total sales, sales returns, '
      'net sales, sales per day for the most recent days and per month. Use '
      'for "how are sales", "sales this month", "daily sales". The dashboard '
      'decides the period of the totals; do NOT present them as a custom date '
      'range. For one specific invoice use get_invoice_details; for today\'s '
      'invoice list use get_today_invoices.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'recent_days': {
        'type': 'integer',
        'description': 'How many of the most recent daily totals to return.',
        'minimum': 1,
        'maximum': 31,
        'default': 7,
      },
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      StatsResult(
        titleKey: 'ai_assistant.card_sales_overview',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.net_sales_text',
            value: '${r['net_sales_text']}',
            emphasized: true,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.sales_total_text',
            value: '${r['sales_total_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.sales_returns_text',
            value: '${r['sales_returns_text']}',
            tone: ResultTone.danger,
          ),
          for (final k in const [
            'cash_on_hand_text',
            'cash_and_banks_text',
            'customers_balance_text',
            'suppliers_balance_text',
          ])
            if (r[k] != null)
              StatItem(labelKey: 'ai_assistant.field.$k', value: '${r[k]}'),
        ],
      );

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final b = ToolSupport.unwrap(await _ds.getBalances());
    final money = await _currency.resolve();
    final days = (args['recent_days'] as int?) ?? 7;
    final daily = b.dailySales.length > days
        ? b.dailySales.sublist(b.dailySales.length - days)
        : b.dailySales;
    return {
      'source': 'home_dashboard',
      'sales_total_text': money.text(b.salesTotal),
      'sales_returns_text': money.text(b.salesReturnTotal),
      'net_sales_text': money.text(b.salesTotal - b.salesReturnTotal),
      'recent_daily_sales': [
        for (final d in daily)
          {'day_of_month': d.day, 'total_text': money.text(d.total)},
      ],
      'monthly_sales': [
        for (final m in b.monthlySales)
          if (m.total != 0)
            {'month': m.month, 'total_text': money.text(m.total)},
      ],
      if (ctx.principal.isFullAccess) ...{
        'cash_on_hand_text': money.text(b.cashOnHandParentBalance),
        'cash_and_banks_text': money.text(b.sumCashBanks),
        'customers_balance_text': money.text(b.customersBalance),
        'suppliers_balance_text': money.text(b.suppliersBalance),
      },
    };
  }
}
