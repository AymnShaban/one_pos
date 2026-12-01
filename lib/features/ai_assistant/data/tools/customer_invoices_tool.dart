import '../../../invoice_collection/invoice_collection_imports.dart'
    show InvoiceCollectionDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_support.dart';

class CustomerInvoicesTool implements AssistantTool {
  CustomerInvoicesTool(this._ds, this._currency);
  final InvoiceCollectionDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_customer_invoices';

  @override
  String get description =>
      'Sales invoices of ONE customer by customer name, with total and '
      'remaining (unpaid) amount per invoice. Use for "فواتير العميل أحمد", '
      '"unpaid invoices of customer X". For one invoice by NUMBER use '
      'get_invoice_details.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'customer_name': {
        'type': 'string',
        'description': 'Customer name or part of it.',
        'minLength': 2,
        'maxLength': 60,
      },
    },
    'required': ['customer_name'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final rows = ToolSupport.unwrap(
      await _ds.searchInvoicesByCustomerName(args['customer_name'] as String),
    );
    final money = await _currency.resolve();
    final remaining = rows.fold<double>(0, (s, x) => s + x.remainder);
    return {
      'customer_query': args['customer_name'],
      'invoice_count': rows.length,
      'total_remaining_text': money.text(remaining),
      'invoices': [
        for (final x in rows)
          {
            'invoice_number': x.invoiceNo,
            'customer': ToolSupport.name(
              x.customerArName,
              x.customerEnName,
              ctx.languageCode,
            ),
            'total_text': money.text(x.totalValue),
            'remaining_text': money.text(x.remainder),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['invoices']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_customer_invoices',
        messageKey: 'ai_assistant.card_empty_search',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_customer_invoices',
      titleArgs: {'count': '${r['invoice_count']}'},
      totalCount: r['invoice_count'] as int?,
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.invoice,
            title: '#${i['invoice_number']}  ·  ${i['customer']}',
            subtitle: ListRowText.key('ai_assistant.row_remaining_amount', {
              'value': '${i['remaining_text']}',
            }),
            value: '${i['total_text']}',
          ),
      ],
    );
  }
}
