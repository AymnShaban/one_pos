import '../../../main_reports/item_profit_report/data/models/item_profit_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';
import '../../../../core/localization/app_languages.dart';

class ItemsProfitTool implements AssistantTool {
  ItemsProfitTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_items_profit';

  @override
  String get description =>
      'Profit per PRODUCT for a date range: most profitable items with '
      'quantity sold, sales value and profit, plus totals. Use for "أكثر '
      'الأصناف ربحاً", "most profitable items this month". Default: this '
      'month. For best sellers by quantity use get_top_selling_items.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': ToolDates.properties,
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.fullAccess;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final branches = ToolSupport.unwrap(await _lookup.getBranches())
        .where((b) => !b.deactivated && ctx.principal.isBranchAllowed(b.id))
        .map((b) => b.id)
        .toList();
    final res = ToolSupport.unwrap(
      await _reports.getItemProfitReport(
        ItemProfitRequestModel(
          startDate: r.from.toIso8601String(),
          endDate: r.toEndOfDay.toIso8601String(),
          branchIds: branches,
          payTypes: const [],
          bsrCodes: const [],
          priceTypeIndex: 0,
          costTypeIndex: 0,
          showReturn: false,
          showWithoutCustomer: false,
          showCustomerBranch: false,
          filterCostZero: false,
          filterCostEqSale: false,
          filterCostBigSale: false,
          language: AppLanguages.backendCode(ctx.languageCode),
        ),
      ),
    );
    final agg = <String, ({double qty, double total, double profit})>{};
    for (final g in res.branchGroups) {
      for (final bill in g.bills) {
        for (final it in bill.items) {
          final n = ToolSupport.name(it.matName, it.matEName, ctx.languageCode);
          final p = agg[n] ?? (qty: 0.0, total: 0.0, profit: 0.0);
          agg[n] = (
            qty: p.qty + it.qty,
            total: p.total + it.total,
            profit: p.profit + it.profit,
          );
        }
      }
    }
    final money = await _currency.resolve();
    final items = agg.entries.toList()
      ..sort((a, b) => b.value.profit.compareTo(a.value.profit));
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'total_sales_text': money.text(res.totalValue),
      'total_cost_text': money.text(res.totalCost),
      'total_profit_text': money.text(res.totalProfit),
      'items': [
        for (final e in items)
          {
            'name': e.key,
            'quantity': e.value.qty,
            'sales_text': money.text(e.value.total),
            'profit_text': money.text(e.value.profit),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_items_profit',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_items_profit',
      ranked: true,
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.chart,
            title: '${i['name']}',
            subtitle: ListRowText.key('ai_assistant.row_sold_value', {
              'n': ToolCards.qty(i['quantity']),
              'value': '${i['sales_text']}',
            }),
            value: '${i['profit_text']}',
          ),
      ],
    );
  }
}
