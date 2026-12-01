import '../../../home/home_imports.dart' show DailyOperationDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_support.dart';

class TodayInvoicesTool implements AssistantTool {
  TodayInvoicesTool(this._ds, this._currency);
  final DailyOperationDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_today_invoices';

  @override
  String get description =>
      'Today\'s invoices: how many, their total value and the most recent '
      'ones (number, time, value, type). Use for "today\'s sales", "how many '
      'invoices today", "last invoice". Only covers TODAY; for other days use '
      'get_sales_overview.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'limit': {
        'type': 'integer',
        'description': 'Max invoices to list (most recent first).',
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
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['invoices']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_today_invoices',
        messageKey: 'ai_assistant.card_empty_today',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_today_invoices',
      titleArgs: {
        'count': '${r['invoice_count']}',
        'total': '${r['total_text']}',
      },
      totalCount: r['invoice_count'] as int?,
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.invoice,
            title: '#${i['invoice_number']}',
            subtitle: ListRowText.raw('${i['type']}  ·  ${i['time']}'),
            value: '${i['total_text']}',
          ),
      ],
    );
  }

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final rows = ToolSupport.unwrap(await _ds.getDailyOperations());
    final money = await _currency.resolve();
    final limit = (args['limit'] as int?) ?? 10;
    double value(String v) => double.tryParse(v.trim()) ?? 0;
    final sorted = [...rows]..sort((a, b) => b.blNo.compareTo(a.blNo));
    final total = rows.fold<double>(0, (s, r) => s + value(r.finalValue));
    return {
      'date': ToolSupport.displayDate(ctx.now),
      'invoice_count': rows.length,
      'total_text': money.text(total),
      'invoices': [
        for (final r in sorted.take(limit))
          {
            'invoice_number': r.blNo,
            'time': r.blDate,
            'total_text': money.text(value(r.finalValue)),
            'type': ToolSupport.name(
              r.patternName,
              r.patternEnName,
              ctx.languageCode,
            ),
          },
      ],
    };
  }
}
