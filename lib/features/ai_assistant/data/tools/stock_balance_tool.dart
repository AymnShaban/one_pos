import '../../../main_reports/item_movement_balance/data/models/item_movement_balance_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';
import 'tool_product_resolver.dart';

class StockBalanceTool implements AssistantTool {
  StockBalanceTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_stock_balance';

  @override
  String get description =>
      'Inventory balance report for a period: opening quantity, quantity in, '
      'quantity out and closing quantity per item (optionally for one product), '
      'with stock value for full-access users. Use for "رصيد المخزون", '
      '"inventory balance this month", "جرد". Default: this month. For a quick '
      '"do we have X / price of X" use search_products; for items running out '
      'use get_low_stock_items.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'product_name': {
        'type': 'string',
        'description': 'Optional product name to limit the report to one item.',
        'maxLength': 60,
      },
      ...ToolDates.properties,
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final query = args['product_name'] as String?;
    final product = query == null
        ? null
        : await resolveToolProduct(_lookup, query, ctx.languageCode);
    final res = ToolSupport.unwrap(
      await _reports.getItemMovementBalanceReport(
        ItemMovementBalanceRequestModel.create(
          fromDate: r.from,
          toDate: r.to,
          materialId: product?.id ?? '',
          arabic: ctx.languageCode == 'ar',
        ),
      ),
    );
    final full = ctx.principal.isFullAccess;
    final money = full ? await _currency.resolve() : null;
    final rows = res.rows.where((x) => !x.isGroupHeader).toList()
      ..sort((a, b) => a.afRasid.compareTo(b.afRasid));
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      if (product != null) 'product': product.name,
      'item_count': rows.length,
      'items': [
        for (final x in rows)
          {
            'name': ToolSupport.name(x.mtName, x.mtEName, ctx.languageCode),
            'opening': x.bRasid,
            'in': x.matEnt,
            'out': x.matOut,
            'closing': x.afRasid,
            if (money != null) 'closing_value_text': money.text(x.afTotal),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_stock_balance',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return TableResult(
      titleKey: 'ai_assistant.card_stock_balance',
      titleArgs: {'from': '${r['from']}', 'to': '${r['to']}'},
      columnKeys: const [
        'ai_assistant.col_item',
        'ai_assistant.col_in',
        'ai_assistant.col_out',
        'ai_assistant.col_closing',
      ],
      numericColumns: const {1, 2, 3},
      rows: [
        for (final i in rows)
          [
            '${i['name']}',
            ToolCards.qty(i['in']),
            ToolCards.qty(i['out']),
            ToolCards.qty(i['closing']),
          ],
      ],
    );
  }
}
