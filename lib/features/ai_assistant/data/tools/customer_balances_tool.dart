import '../../../customer_account_statement/customer_account_imports.dart'
    show CustomerSupplierDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_support.dart';

class CustomerBalancesTool implements AssistantTool {
  CustomerBalancesTool(this._ds, this._currency);
  final CustomerSupplierDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_customer_balances';

  @override
  String get description =>
      'Ranking of customer and supplier account balances (who owes the most / '
      'whom we owe the most). Use for "مين أكتر عميل عليه فلوس", "top debtors", '
      '"supplier balances". For ONE named customer use search_customers.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'direction': {
        'type': 'string',
        'description':
            'owed_to_us = highest positive (debit) balances; owed_by_us = most negative (credit) balances.',
        'enum': ['owed_to_us', 'owed_by_us'],
        'default': 'owed_to_us',
      },
      'limit': {
        'type': 'integer',
        'description': 'How many accounts.',
        'minimum': 1,
        'maximum': 20,
        'default': 10,
      },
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
    double bal(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    final owedToUs = args['direction'] != 'owed_by_us';
    final limit = (args['limit'] as int?) ?? 10;
    final rows =
        ToolSupport.unwrap(await _ds.getCustomerSuppliers())
            .where((a) => owedToUs ? bal(a.balance) > 0 : bal(a.balance) < 0)
            .toList()
          ..sort(
            (a, b) => owedToUs
                ? bal(b.balance).compareTo(bal(a.balance))
                : bal(a.balance).compareTo(bal(b.balance)),
          );
    final money = await _currency.resolve();
    return {
      'direction': owedToUs ? 'owed_to_us' : 'owed_by_us',
      'accounts': [
        for (final a in rows.take(limit))
          {
            'name': ToolSupport.name(a.acName, a.acEName, ctx.languageCode),
            if ((a.acCode ?? '').isNotEmpty) 'code': a.acCode,
            'balance_text': money.text(bal(a.balance)),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['accounts']);
    if (rows.isEmpty) {
      return const EmptyResult(titleKey: 'ai_assistant.card_balances');
    }
    return ListResult(
      titleKey: r['direction'] == 'owed_by_us'
          ? 'ai_assistant.card_balances_payable'
          : 'ai_assistant.card_balances',
      ranked: true,
      rows: [
        for (final a in rows)
          ListRow(
            icon: ResultIcon.customer,
            title: '${a['name']}',
            subtitle: a['code'] == null
                ? null
                : ListRowText.raw('${a['code']}'),
            value: '${a['balance_text']}',
          ),
      ],
    );
  }
}
