import '../../../home/home_imports.dart' show LowStockDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'tool_support.dart';

class LowStockTool implements AssistantTool {
  LowStockTool(this._ds);
  final LowStockDataSource _ds;

  @override
  String get name => 'get_low_stock_items';

  @override
  String get description =>
      'Items with the lowest stock quantity (items to reorder). Use for "low '
      'stock", "what is running out", "النواقص", "أصناف قاربت على النفاد".';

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
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_low_stock',
        messageKey: 'ai_assistant.card_empty_low_stock',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_low_stock',
      titleArgs: {'count': '${rows.length}'},
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.product,
            title: '${i['name']}',
            badge: ListRowText.key('ai_assistant.row_remaining', {
              'n': ToolCards.qty(i['quantity']),
            }),
            badgeTone: ToolCards.stockTone(i['quantity']),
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
    final items = ToolSupport.unwrap(await _ds.getLowStockItems(top: limit));
    return {
      'items': [
        for (final i in items.take(limit))
          {
            'name': ToolSupport.name(i.mtName, i.mteName, ctx.languageCode),
            'quantity': i.totalQty,
          },
      ],
    };
  }
}
