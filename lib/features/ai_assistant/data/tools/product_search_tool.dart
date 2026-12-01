import '../../../new_invoice/new_invoice_imports.dart'
    show ProductSearchDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

class ProductSearchTool implements AssistantTool {
  ProductSearchTool(this._ds, this._currency);
  final ProductSearchDataSource _ds;
  final LocalCurrencyResolver _currency;

  static const int defaultPatternId = 0;

  @override
  String get name => 'search_products';

  @override
  String get description =>
      'Find products by name, code or barcode and return their stock '
      'quantity, category and (if allowed) selling price. Use for "do we have '
      'X", "price of X", "stock of X", "كم سعر", "هل يوجد". Needs a search '
      'text of at least 2 characters.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'query': {
        'type': 'string',
        'description': 'Product name, part of the name, code or barcode.',
        'minLength': 2,
        'maxLength': 60,
      },
      'limit': {
        'type': 'integer',
        'description': 'Max products to return.',
        'minimum': 1,
        'maximum': 20,
        'default': 10,
      },
    },
    'required': ['query'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['products']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_products',
        messageKey: 'ai_assistant.card_empty_search',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_products',
      totalCount: r['found'] as int?,
      rows: [
        for (final p in rows)
          ListRow(
            icon: ResultIcon.product,
            title: '${p['name']}',
            subtitle: ListRowText.key('ai_assistant.row_stock', {
              'n': ToolCards.qty(p['stock_quantity']),
            }),
            value: p['price_text'] as String?,
            badge: p['price_text'] == null
                ? ListRowText.key('ai_assistant.row_stock_short', {
                    'n': ToolCards.qty(p['stock_quantity']),
                  })
                : null,
            badgeTone: ToolCards.stockTone(p['stock_quantity']),
          ),
      ],
    );
  }

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final query = args['query'] as String;
    final limit = (args['limit'] as int?) ?? 10;
    final looksLikeBarcode = RegExp(r'^\d{6,}$').hasMatch(query);
    var items = looksLikeBarcode
        ? ToolSupport.unwrap(await _ds.searchByBarcode(query))
        : const <Never>[];
    if (items.isEmpty) {
      items = ToolSupport.unwrap(
        await _ds.searchProducts(
          page: 1,
          limit: limit,
          patternId: defaultPatternId,
          search: query,
        ),
      );
    }
    final showPrice = ctx.principal.allows(ToolAccess.prices);
    final money = showPrice ? await _currency.resolve() : null;
    return {
      'query': query,
      'found': items.length,
      if (!showPrice) 'prices_hidden': 'not permitted for this user',
      'products': [
        for (final p in items.take(limit))
          {
            'name': ToolSupport.name(
              p.productArName,
              p.productEnName,
              ctx.languageCode,
            ),
            if (p.productCode.isNotEmpty) 'code': p.productCode,
            if (p.barCode.isNotEmpty) 'barcode': p.barCode,
            'category': ToolSupport.name(
              p.categoryArName,
              p.categoryEnName,
              ctx.languageCode,
            ),
            'stock_quantity': p.stockQuantity,
            if (money != null) 'price_text': money.text(p.price),
          },
      ],
    };
  }
}
