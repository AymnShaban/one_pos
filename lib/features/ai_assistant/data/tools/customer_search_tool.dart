import '../../../basket/basket_imports.dart' show AccountSearchDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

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
