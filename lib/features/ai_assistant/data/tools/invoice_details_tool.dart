import '../../../invoice_collection/invoice_collection_imports.dart'
    show InvoiceCollectionDataSource;
import '../../../new_invoice/new_invoice_imports.dart'
    show NewInvoiceDataSource;
import '../../../../core/utils/money_format.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'tool_support.dart';

class InvoiceDetailsTool implements AssistantTool {
  InvoiceDetailsTool(this._search, this._invoices);
  final InvoiceCollectionDataSource _search;
  final NewInvoiceDataSource _invoices;

  @override
  String get name => 'get_invoice_details';

  @override
  String get description =>
      'Details of ONE sales invoice by its invoice number: date, type (sale '
      'or return), customer name, branch, cashier, items (name, quantity, '
      'unit price, line total), totals, paid amount and payment methods. Use '
      'when the user gives an invoice number ("invoice 10316", "فاتورة رقم '
      '10316"). If no number is given, ask for it.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'invoice_number': {
        'type': 'integer',
        'description': 'The invoice number printed on the receipt.',
        'minimum': 1,
      },
    },
    'required': ['invoice_number'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final items = ToolCards.maps(r['items']);
    return EntityResult(
      titleKey: r['type'] == 'sales_return'
          ? 'ai_assistant.card_return_invoice'
          : 'ai_assistant.card_invoice',
      heading: '#${r['invoice_number']}',
      icon: ResultIcon.invoice,
      fields: [
        for (final k in const ['date', 'customer', 'branch', 'cashier'])
          if (r[k] != null)
            StatItem(labelKey: 'ai_assistant.field.$k', value: '${r[k]}'),
        if ((r['payment_methods'] as List?)?.isNotEmpty ?? false)
          StatItem(
            labelKey: 'ai_assistant.field.payment_methods',
            value: (r['payment_methods'] as List).join('، '),
          ),
      ],
      table: TableResult(
        titleKey: 'ai_assistant.card_invoice_items',
        titleArgs: {'count': '${r['item_count']}'},
        columnKeys: const [
          'ai_assistant.col_item',
          'ai_assistant.col_qty',
          'ai_assistant.col_price',
          'ai_assistant.col_total',
        ],
        numericColumns: const {1, 2, 3},
        rows: [
          for (final i in items)
            [
              '${i['name']}',
              ToolCards.qty(i['quantity']),
              '${i['unit_price_text']}',
              '${i['line_total_text']}',
            ],
        ],
        footer: [
          StatItem(
            labelKey: 'ai_assistant.field.subtotal_text',
            value: '${r['subtotal_text']}',
          ),
          if (r['discount_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.discount_text',
              value: '${r['discount_text']}',
              tone: ResultTone.danger,
            ),
          if (r['addition_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.addition_text',
              value: '${r['addition_text']}',
            ),
          StatItem(
            labelKey: 'ai_assistant.field.total_text',
            value: '${r['total_text']}',
            emphasized: true,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.paid_text',
            value: '${r['paid_text']}',
          ),
        ],
      ),
    );
  }

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final number = args['invoice_number'] as int;
    final matches = ToolSupport.unwrap(
      await _search.searchInvoicesByNumber('$number'),
    ).where((r) => r.invoiceNo.toInt() == number).toList();
    if (matches.isEmpty) {
      throw ToolError(
        ToolErrorCode.notFound,
        parameter: 'invoice_number',
        detail: 'no invoice number $number',
      );
    }
    final inv = ToolSupport.unwrap(
      await _invoices.getInvoiceForEdit(
        invoiceId: matches.first.invoiceId.toInt(),
        invoiceNo: number,
      ),
    );
    final cur = inv.currencySymbol?.trim() ?? '';
    String m(num v) => formatMoney(v, cur);
    final isAr = ctx.languageCode == 'ar';
    final paid = inv.payWays.isEmpty
        ? inv.finalValue
        : inv.payWays.fold<double>(0, (s, p) => s + p.localValue);
    final isReturn = inv.invoiceTypeId != null && inv.invoiceTypeId != 1;
    return {
      'invoice_number': inv.invoiceNo,
      if (inv.invoiceDate != null)
        'date': ToolSupport.displayDate(inv.invoiceDate!),
      'type': isReturn ? 'sales_return' : 'sale',
      if ((inv.customerName ?? '').trim().isNotEmpty)
        'customer': inv.customerName!.trim(),
      if ((inv.companyBranchName ?? '').trim().isNotEmpty)
        'branch': inv.companyBranchName!.trim(),
      if ((inv.createdBy ?? '').trim().isNotEmpty)
        'cashier': inv.createdBy!.trim(),
      'item_count': inv.items.length,
      'items': [
        for (final it in inv.items)
          {
            'name': it.displayName(isAr),
            'quantity': it.quantity,
            if ((it.unitName ?? '').trim().isNotEmpty)
              'unit': it.unitName!.trim(),
            'unit_price_text': m(it.price),
            'line_total_text': m(it.totalValue),
          },
      ],
      'subtotal_text': m(inv.totalValue),
      if (inv.totalDiscount != 0) 'discount_text': m(inv.totalDiscount),
      if (inv.totalAddition != 0) 'addition_text': m(inv.totalAddition),
      'total_text': m(inv.finalValue),
      'paid_text': m(paid),
      'payment_methods': [
        for (final p in inv.payWays)
          ToolSupport.name(p.payWayName, p.payWayEnName, ctx.languageCode),
      ].where((n) => n.isNotEmpty).toSet().toList(),
    };
  }
}
