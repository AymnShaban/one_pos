import '../../../home/home_imports.dart' show TopSellingDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

class TopSellingTool implements AssistantTool {
  TopSellingTool(this._ds, this._currency);
  final TopSellingDataSource _ds;
  final LocalCurrencyResolver _currency;

  static const int fetchSize = 20;

  @override
  String get name => 'get_top_selling_items';

  @override
  String get description =>
      'Best-selling items ranked by quantity sold (default) or by revenue. '
      'Use for "best sellers", "most sold items", "الأكثر مبيعاً". Revenue is '
      'only available to users allowed to see prices.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'limit': {
        'type': 'integer',
        'description': 'How many items.',
        'minimum': 1,
        'maximum': 20,
        'default': 10,
      },
      'sort_by': {
        'type': 'string',
        'description': 'Ranking: by quantity or by revenue.',
        'enum': ['quantity', 'revenue'],
        'default': 'quantity',
      },
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(titleKey: 'ai_assistant.card_top_selling');
    }
    return ListResult(
      titleKey: r['ranked_by'] == 'revenue'
          ? 'ai_assistant.card_top_selling_revenue'
          : 'ai_assistant.card_top_selling',
      ranked: true,
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.chart,
            title: '${i['name']}',
            subtitle: ListRowText.key('ai_assistant.row_sold', {
              'n': ToolCards.qty(i['quantity_sold']),
            }),
            value: i['revenue_text'] as String?,
            badge: i['revenue_text'] == null
                ? ListRowText.key('ai_assistant.row_sold', {
                    'n': ToolCards.qty(i['quantity_sold']),
                  })
                : null,
            badgeTone: ResultTone.info,
          ),
      ],
    );
  }

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final limit = (args['limit'] as int?) ?? 10;
    final byRevenue = args['sort_by'] == 'revenue';
    final showPrice = ctx.principal.allows(ToolAccess.prices);
    if (byRevenue && !showPrice) {
      throw const ToolError(
        ToolErrorCode.permissionDenied,
        detail: 'revenue is not visible to this user',
      );
    }
    final rows = ToolSupport.unwrap(
      await _ds.getTopSellingItems(top: fetchSize, sortBy: 'qty'),
    );
    final sorted = [...rows];
    if (byRevenue) {
      sorted.sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));
    }
    final money = showPrice ? await _currency.resolve() : null;
    return {
      'ranked_by': byRevenue ? 'revenue' : 'quantity',
      if (byRevenue) 'note': 'ranked among the top $fetchSize by quantity',
      'items': [
        for (final i in sorted.take(limit))
          {
            'name': ToolSupport.name(i.arName, i.enName, ctx.languageCode),
            'quantity_sold': i.totalQty,
            if (money != null) 'revenue_text': money.text(i.totalRevenue),
          },
      ],
    };
  }
}
