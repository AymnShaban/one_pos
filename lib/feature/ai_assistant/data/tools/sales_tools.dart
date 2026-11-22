import '../../../main/home/home_imports.dart'
    show DashboardDataSource, DailyOperationDataSource;
import '../../../main/invoice_collection/invoice_collection_imports.dart'
    show InvoiceCollectionDataSource;
import '../../../main/main_reports/branch_profit_report/data/models/branch_profit_request_model.dart';
import '../../../main/main_reports/shared/data/reports_data_source.dart';
import '../../../main/main_reports/shared/data/reports_lookup_data_source.dart';
import '../../../main/new_invoice/new_invoice_imports.dart'
    show NewInvoiceDataSource;
import '../../../../core/utils/money_format.dart';
import '../../domain/assistant_tool.dart';
import '../../domain/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

/// `get_sales_overview` — the Home dashboard's sales figures.
class SalesOverviewTool implements AssistantTool {
  SalesOverviewTool(this._ds, this._currency);
  final DashboardDataSource _ds;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_sales_overview';

  @override
  String get description =>
      'Sales totals shown on the Home dashboard: total sales, sales returns, '
      'net sales, sales per day for the most recent days and per month. Use '
      'for "how are sales", "sales this month", "daily sales". The dashboard '
      'decides the period of the totals; do NOT present them as a custom date '
      'range. For one specific invoice use get_invoice_details; for today\'s '
      'invoice list use get_today_invoices.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'recent_days': {
        'type': 'integer',
        'description': 'How many of the most recent daily totals to return.',
        'minimum': 1,
        'maximum': 31,
        'default': 7,
      },
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      StatsResult(
        titleKey: 'ai_assistant.card_sales_overview',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.net_sales_text',
            value: '${r['net_sales_text']}',
            emphasized: true,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.sales_total_text',
            value: '${r['sales_total_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.sales_returns_text',
            value: '${r['sales_returns_text']}',
            tone: ResultTone.danger,
          ),
          for (final k in const [
            'cash_on_hand_text',
            'cash_and_banks_text',
            'customers_balance_text',
            'suppliers_balance_text',
          ])
            if (r[k] != null)
              StatItem(labelKey: 'ai_assistant.field.$k', value: '${r[k]}'),
        ],
      );

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final b = ToolSupport.unwrap(await _ds.getBalances());
    final money = await _currency.resolve();
    final days = (args['recent_days'] as int?) ?? 7;
    final daily = b.dailySales.length > days
        ? b.dailySales.sublist(b.dailySales.length - days)
        : b.dailySales;
    return {
      'source': 'home_dashboard',
      'sales_total_text': money.text(b.salesTotal),
      'sales_returns_text': money.text(b.salesReturnTotal),
      'net_sales_text': money.text(b.salesTotal - b.salesReturnTotal),
      'recent_daily_sales': [
        for (final d in daily)
          {'day_of_month': d.day, 'total_text': money.text(d.total)},
      ],
      'monthly_sales': [
        for (final m in b.monthlySales)
          if (m.total != 0)
            {'month': m.month, 'total_text': money.text(m.total)},
      ],
      // Cash and account balances: full-access users only.
      if (ctx.principal.isFullAccess) ...{
        'cash_on_hand_text': money.text(b.cashOnHandParentBalance),
        'cash_and_banks_text': money.text(b.sumCashBanks),
        'customers_balance_text': money.text(b.customersBalance),
        'suppliers_balance_text': money.text(b.suppliersBalance),
      },
    };
  }
}

/// `get_today_invoices` — today's sales invoices.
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

/// `get_invoice_details` — one sales invoice by its number.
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
      // The assistant re-asks for the number (does not guess).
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

/// `get_branch_profit` — sales, cost and profit per branch (full access).
class BranchProfitTool implements AssistantTool {
  BranchProfitTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  static const int maxSpanDays = 366;

  @override
  String get name => 'get_branch_profit';

  @override
  String get description =>
      'Profit report for a date range: total sales, cost, gross profit, '
      'expenses and net profit, overall and per branch. Use for "profit this '
      'month", "أرباح الفروع", "net profit". Dates are yyyy-MM-dd; default is '
      'the current month to date. Optionally filter one branch by name.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      ...ToolDates.properties,
      'branch_name': {
        'type': 'string',
        'description': 'Optional branch name (or part of it) to filter.',
        'maxLength': 60,
      },
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.fullAccess;

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      StatsResult(
        titleKey: 'ai_assistant.card_branch_profit',
        subtitle: '${r['from']} – ${r['to']}',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.net_profit_text',
            value: '${r['net_profit_text']}',
            emphasized: true,
            tone: ToolCards.signTone(r['net_profit_text']),
          ),
          StatItem(
            labelKey: 'ai_assistant.field.total_sales_text',
            value: '${r['total_sales_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.total_cost_text',
            value: '${r['total_cost_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.gross_profit_text',
            value: '${r['gross_profit_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.expenses_text',
            value: '${r['expenses_text']}',
            tone: ResultTone.danger,
          ),
        ],
      );

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final range = resolveToolRange(
      args,
      ctx,
      DefaultFrom.monthStart,
      maxDays: maxSpanDays,
    );
    final from = range.from;
    final to = range.to;

    final filter = args['branch_name'] as String?;
    final allowed = ToolSupport.unwrap(await _lookup.getBranches())
        .where((b) => !b.deactivated && ctx.principal.isBranchAllowed(b.id))
        .toList();
    if (allowed.isEmpty) {
      throw const ToolError(ToolErrorCode.branchNotAllowed);
    }
    // A name picks ONE branch; several matches → the user chooses.
    final branches = filter == null
        ? allowed
        : [
            pickOne(
              allowed,
              filter,
              parameter: 'branch_name',
              names: (b) => [b.braName, b.braEName],
              code: (b) => b.braCode,
              label: (b) =>
                  ToolSupport.name(b.braName, b.braEName, ctx.languageCode),
            ),
          ];

    final r = ToolSupport.unwrap(
      await _reports.getBranchProfitReport(
        BranchProfitRequestModel(
          fromDate: from,
          toDate: to,
          branchIDs: [for (final b in branches) b.id],
        ),
      ),
    );
    final money = await _currency.resolve();
    return {
      'from': ToolSupport.displayDate(from),
      'to': ToolSupport.displayDate(to),
      'branches': [
        for (final b in branches)
          ToolSupport.name(b.braName, b.braEName, ctx.languageCode),
      ],
      'total_sales_text': money.text(r.totalSales),
      'total_cost_text': money.text(r.totalCost),
      'gross_profit_text': money.text(r.totalBenifit),
      'expenses_text': money.text(r.totalExpended),
      'net_profit_text': money.text(r.totalNetProfit),
      'rows': [
        for (final row in r.rows)
          {
            'branch': ToolSupport.name(
              row.branchName,
              row.branchEName,
              ctx.languageCode,
            ),
            if ((row.periodLabel ?? '').isNotEmpty) 'period': row.periodLabel,
            'sales_text': money.text(row.totalSales),
            'cost_text': money.text(row.cost),
            'net_profit_text': money.text(row.netProfit),
          },
      ],
    };
  }
}
