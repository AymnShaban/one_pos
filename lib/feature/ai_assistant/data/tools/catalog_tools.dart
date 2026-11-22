import '../../../main/basket/basket_imports.dart' show AccountSearchDataSource;
import '../../../main/home/home_imports.dart'
    show LowStockDataSource, TopSellingDataSource;
import '../../../main/new_invoice/new_invoice_imports.dart'
    show ProductSearchDataSource;
import '../../domain/assistant_tool.dart';
import '../../domain/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

/// `search_products` — product lookup by name / code / barcode.
class ProductSearchTool implements AssistantTool {
  ProductSearchTool(this._ds, this._currency);
  final ProductSearchDataSource _ds;
  final LocalCurrencyResolver _currency;

  /// Same default the POS sales screen uses before a pattern is chosen
  /// (`SalesBloc`: `patternId: _selectedPatternId ?? 0`).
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

/// `get_low_stock_items` — items running low.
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

/// `get_top_selling_items` — best sellers.
class TopSellingTool implements AssistantTool {
  TopSellingTool(this._ds, this._currency);
  final TopSellingDataSource _ds;
  final LocalCurrencyResolver _currency;

  /// Rows fetched before local re-sorting by revenue.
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
    // The app only ever sends sortBy=qty (verified); revenue ranking is done
    // here on the fetched rows instead of guessing a server value.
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

/// `search_customers` — customer lookup with balance.
class CustomerSearchTool implements AssistantTool {
  CustomerSearchTool(this._ds, this._currency);
  final AccountSearchDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'search_customers';

  @override
  String get description =>
      'Find customers by name or code and return their account balance (if '
      'allowed). Use for "balance of customer X", "رصيد العميل". Phone '
      'numbers are masked; addresses are never returned. Needs at least 2 '
      'characters.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'query': {
        'type': 'string',
        'description': 'Customer name, part of it, or account code.',
        'minLength': 2,
        'maxLength': 60,
      },
      'limit': {
        'type': 'integer',
        'description': 'Max customers to return.',
        'minimum': 1,
        'maximum': 10,
        'default': 5,
      },
    },
    'required': ['query'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['customers']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_customers',
        messageKey: 'ai_assistant.card_empty_search',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_customers',
      totalCount: r['found'] as int?,
      rows: [
        for (final c in rows)
          ListRow(
            icon: ResultIcon.customer,
            title: '${c['name']}',
            subtitle: ListRowText.raw(
              [c['code'], c['phone_masked']].whereType<String>().join('  ·  '),
            ),
            value: c['balance_text'] as String?,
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
    final limit = (args['limit'] as int?) ?? 5;
    final rows = ToolSupport.unwrap(await _ds.searchCustomers(query));
    final showBalance = ctx.principal.allows(ToolAccess.prices);
    final money = showBalance ? await _currency.resolve() : null;
    return {
      'query': query,
      'found': rows.length,
      if (!showBalance) 'balances_hidden': 'not permitted for this user',
      'customers': [
        for (final c in rows.take(limit))
          {
            'name': ToolSupport.name(
              c.accountArName,
              c.accountEnName,
              ctx.languageCode,
            ),
            if (c.accountCode.isNotEmpty) 'code': c.accountCode,
            if (money != null) 'balance_text': money.text(c.balance),
            if (ToolSupport.maskPhone(c.phone) != null)
              'phone_masked': ToolSupport.maskPhone(c.phone),
          },
      ],
    };
  }
}
