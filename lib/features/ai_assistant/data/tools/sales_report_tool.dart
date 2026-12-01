import '../../../invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource;
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'sales_report_query.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

class SalesReportTool implements AssistantTool {
  SalesReportTool(this._reports, this._branches, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final BranchDataSource _branches;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_sales_report';

  @override
  String get description =>
      'Sales totals for a SPECIFIC date range (and optionally one branch): '
      'sales value, quantity, payment-method breakdown, per branch. Use for '
      '"sales yesterday", "sales last week", "مبيعات الشهر الماضي", "مبيعات '
      'فرع حولي". Default range: today. Do NOT use for best-selling items '
      '(get_top_selling_items) or for today\'s invoice list (get_today_invoices).';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      ...ToolDates.properties,
      'branch_name': SalesReportQuery.branchProperty,
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final fetched = await SalesReportQuery(
      _reports,
      _branches,
      _lookup,
    ).fetch(args, ctx);
    final r = fetched.range;
    final res = fetched.response;
    final money = await _currency.resolve();
    final full = ctx.principal.isFullAccess;
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'groups': [
        for (final p in res.pages)
          {
            'title': p.cardHeaderText.trim(),
            'sales_text': moneyFromServer(p.sumFinalValue, money),
            'quantity': p.sumQty.trim(),
            if (p.paymentMethods.trim().isNotEmpty)
              'payment_methods': p.paymentMethods.trim(),
            if (full) 'cost_text': moneyFromServer(p.sumBliCost, money),
            if (full) 'profit_text': moneyFromServer(p.sumProfit, money),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final groups = ToolCards.maps(r['groups']);
    if (groups.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_sales_report',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    if (groups.length == 1) {
      final g = groups.single;
      return StatsResult(
        titleKey: 'ai_assistant.card_sales_report',
        subtitle: '${r['from']} – ${r['to']}',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.sales_text',
            value: '${g['sales_text']}',
            emphasized: true,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.quantity',
            value: '${g['quantity']}',
          ),
          if (g['payment_methods'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.payment_methods',
              value: '${g['payment_methods']}',
            ),
          if (g['profit_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.profit_text',
              value: '${g['profit_text']}',
              tone: ResultTone.success,
            ),
        ],
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_sales_report',
      subtitle: '${r['from']} – ${r['to']}',
      rows: [
        for (final g in groups)
          ListRow(
            icon: ResultIcon.branch,
            title: '${g['title']}',
            subtitle: ListRowText.key('ai_assistant.row_qty', {
              'n': '${g['quantity']}',
            }),
            value: '${g['sales_text']}',
          ),
      ],
    );
  }
}
