import '../../../main/basket/basket_imports.dart' show PayWaysDataSource;
import '../../../main/customer_account_statement/customer_account_imports.dart'
    show
        CustomerSupplierDataSource,
        CustomerStatementDataSource,
        CustomerAccountReportSourceDataSource;
import '../../../main/customer_account_statement/data/models/report_source_request_model.dart'
    as stmt
    show CustomerStatementRequestModel, ReportSourceModel;
import '../../../main/home/home_imports.dart' show DashboardDataSource;
import '../../../main/invoice_collection/invoice_collection_imports.dart'
    show InvoiceCollectionDataSource;
import '../../../main/invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource;
import '../../../main/main_reports/live_sales_report/live_sales_report_imports.dart'
    show SalesMovementsReportRequest;
import '../../../main/main_reports/expense_analysis/data/models/expense_report_request_model.dart';
import '../../../main/main_reports/invoices_profit/data/models/invoice_profit_request_model.dart';
import '../../../main/main_reports/item_movement_balance/data/models/item_movement_balance_request_model.dart';
import '../../../main/main_reports/item_profit_report/data/models/item_profit_request_model.dart';
import '../../../main/main_reports/items_movement/data/models/item_movement_request_model.dart';
import '../../../main/main_reports/receipts_and_payments_movement_report/data/models/et_movement_request_model.dart';
import '../../../main/main_reports/revenue_analysis/data/models/revenue_report_request_model.dart';
import '../../../main/main_reports/shared/data/reports_data_source.dart';
import '../../../main/main_reports/shared/data/reports_lookup_data_source.dart';
import '../../../main/new_invoice/new_invoice_imports.dart'
    show CategoryDataSource;
import '../../domain/assistant_tool.dart';
import '../../domain/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

export 'tool_dates.dart' show ToolDateRange;

// ── shared helpers ─────────────────────────────────────────────────────────

/// Server-preformatted numbers ("1,234.50") → shared money format.
String _moneyFromServer(String raw, ToolMoney money) {
  final n = double.tryParse(raw.replaceAll(RegExp(r'[^0-9.\-]'), ''));
  return n == null ? raw.trim() : money.text(n);
}


// ── get_sales_report ───────────────────────────────────────────────────────

/// `get_sales_report` — sales for ANY date range (live sales report).
class SalesReportTool implements AssistantTool {
  SalesReportTool(this._reports, this._branches, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final BranchDataSource _branches;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_sales_report';

  @override
  String get description =>
      'Sales totals for a SPECIFIC date range (and optionally one branch): '
      'sales value, quantity, payment-method breakdown, per branch. Use for '
      '"sales yesterday", "sales last week", "مبيعات الشهر الماضي", "مبيعات '
      'فرع حولي". Default range: today. Do NOT use for best-selling items '
      '(get_top_selling_items) or for today\'s invoice list (get_today_invoices).';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      ...ToolDates.properties,
      'branch_name': {
        'type': 'string',
        'description': 'Optional branch name (or part of it).',
        'maxLength': 60,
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
    final r = resolveToolRange(args, ctx, DefaultFrom.today);
    final filter = args['branch_name'] as String?;
    final all = ToolSupport.unwrap(await _branches.getBranches())
        .where(
          (b) => !b.deactivated && ctx.principal.isBranchAllowed(b.branchId),
        )
        .toList();
    if (all.isEmpty) throw const ToolError(ToolErrorCode.branchNotAllowed);
    final chosen = filter == null
        ? all
        : [
            pickOne(
              all,
              filter,
              parameter: 'branch_name',
              names: (b) => [b.branchArName, b.branchEnName],
              code: (b) => b.branchCode,
              label: (b) => ToolSupport.name(
                b.branchArName,
                b.branchEnName,
                ctx.languageCode,
              ),
            ),
          ];
    // The screen always sends every delegate (seller); same here.
    final delegates = (await _lookup.getDelegates()).fold(
      (_) => const <int>[],
      (l) => [for (final d in l) d.empId],
    );
    final res = ToolSupport.unwrap(
      await _reports.getLiveSalesReport(
        SalesMovementsReportRequest(
          fromDate: r.from,
          toDate: r.to,
          branchIds: [for (final b in chosen) b.branchId],
          delegateIds: delegates,
          allBranchesChecked: chosen.length == all.length,
          allSalesManChecked: true,
          showSalesManChecked: false,
          weightChecked: false,
          showByBranchCurrencyChecked: false,
          cultureName: ctx.languageCode,
        ),
      ),
    );
    final money = await _currency.resolve();
    final full = ctx.principal.isFullAccess;
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'groups': [
        for (final p in res.pages)
          {
            'title': p.cardHeaderText.trim(),
            'sales_text': _moneyFromServer(p.sumFinalValue, money),
            'quantity': p.sumQty.trim(),
            if (p.paymentMethods.trim().isNotEmpty)
              'payment_methods': p.paymentMethods.trim(),
            if (full) 'cost_text': _moneyFromServer(p.sumBliCost, money),
            if (full) 'profit_text': _moneyFromServer(p.sumProfit, money),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final groups = ToolCards.maps(r['groups']);
    if (groups.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_sales_report',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    if (groups.length == 1) {
      final g = groups.single;
      return StatsResult(
        titleKey: 'ai_assistant.card_sales_report',
        subtitle: '${r['from']} – ${r['to']}',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.sales_text',
            value: '${g['sales_text']}',
            emphasized: true,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.quantity',
            value: '${g['quantity']}',
          ),
          if (g['payment_methods'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.payment_methods',
              value: '${g['payment_methods']}',
            ),
          if (g['profit_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.profit_text',
              value: '${g['profit_text']}',
              tone: ResultTone.success,
            ),
        ],
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_sales_report',
      rows: [
        for (final g in groups)
          ListRow(
            icon: ResultIcon.branch,
            title: '${g['title']}',
            subtitle: ListRowText.key('ai_assistant.row_qty', {
              'n': '${g['quantity']}',
            }),
            value: '${g['sales_text']}',
          ),
      ],
    );
  }
}

// ── get_expenses_summary / get_revenues_summary ────────────────────────────

abstract class _AccountAnalysisTool implements AssistantTool {
  _AccountAnalysisTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  String get cardKey;

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      ...ToolDates.properties,
      'account_name': {
        'type': 'string',
        'description':
            'Optional account name to analyse (default: the main account).',
        'maxLength': 60,
      },
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.fullAccess;

  Future<List<({int id, String name})>> accounts();

  Future<
    ({
      List<({String name, double total})> rows,
      Map<String, double> monthly,
      double grand,
    })
  >
  report(int accountId, ToolDateRange r);

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.yearStart);
    final list = await accounts();
    final filter = args['account_name'] as String?;
    if (list.isEmpty) {
      throw const ToolError(ToolErrorCode.notFound, detail: 'no accounts');
    }
    final picked = filter == null
        ? list.take(1).toList()
        : [
            pickOne(
              list,
              filter,
              parameter: 'account_name',
              names: (a) => [a.name],
              label: (a) => a.name,
            ),
          ];
    final data = await report(picked.first.id, r);
    final money = await _currency.resolve();
    final rows = [...data.rows]..sort((a, b) => b.total.compareTo(a.total));
    return {
      'account': picked.first.name,
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'grand_total_text': money.text(data.grand),
      'accounts': [
        for (final a in rows)
          {'name': a.name, 'total_text': money.text(a.total)},
      ],
      'by_month': [
        for (final e in data.monthly.entries)
          {'period': e.key, 'total_text': money.text(e.value)},
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['accounts']);
    if (rows.isEmpty) {
      return EmptyResult(
        titleKey: cardKey,
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return TableResult(
      titleKey: cardKey,
      titleArgs: {'from': '${r['from']}', 'to': '${r['to']}'},
      columnKeys: const ['ai_assistant.col_account', 'ai_assistant.col_total'],
      numericColumns: const {1},
      rows: [
        for (final a in rows) ['${a['name']}', '${a['total_text']}'],
      ],
      footer: [
        StatItem(
          labelKey: 'ai_assistant.field.grand_total_text',
          value: '${r['grand_total_text']}',
          emphasized: true,
        ),
      ],
    );
  }
}

/// `get_expenses_summary`.
class ExpensesSummaryTool extends _AccountAnalysisTool {
  ExpensesSummaryTool(super.reports, super.lookup, super.currency);

  @override
  String get name => 'get_expenses_summary';

  @override
  String get cardKey => 'ai_assistant.card_expenses';

  @override
  String get description =>
      'Expense analysis for a date range: total expenses and the biggest '
      'expense accounts (rent, salaries…), with monthly totals. Use for '
      '"expenses this year", "المصروفات", "أكبر المصاريف". Default: this year '
      'to date. Not for sales or profit.';

  @override
  Future<List<({int id, String name})>> accounts() async => [
    for (final a in ToolSupport.unwrap(await _lookup.getExpenseAccounts()))
      (id: a.id, name: a.name),
  ];

  @override
  Future<
    ({
      List<({String name, double total})> rows,
      Map<String, double> monthly,
      double grand,
    })
  >
  report(int accountId, ToolDateRange r) async {
    final res = ToolSupport.unwrap(
      await _reports.getExpenseReport(
        ExpenseReportRequestModel(
          accountId: accountId,
          startDate: r.from,
          endDate: r.toEndOfDay,
        ),
      ),
    );
    return (
      rows: [
        for (final a in res.accounts) (name: a.accountName, total: a.total),
      ],
      monthly: res.monthlyTotals,
      grand: res.grandTotal,
    );
  }
}

/// `get_revenues_summary`.
class RevenuesSummaryTool extends _AccountAnalysisTool {
  RevenuesSummaryTool(super.reports, super.lookup, super.currency);

  @override
  String get name => 'get_revenues_summary';

  @override
  String get cardKey => 'ai_assistant.card_revenues';

  @override
  String get description =>
      'Revenue analysis by revenue ACCOUNT for a date range (accounting '
      'revenues, other income), with monthly totals. Use for "الإيرادات", '
      '"revenue accounts this year". Default: this year to date. For sales '
      'figures use get_sales_report instead.';

  @override
  Future<List<({int id, String name})>> accounts() async => [
    for (final a in ToolSupport.unwrap(await _lookup.getRevenueAccounts()))
      (id: a.id, name: a.name),
  ];

  @override
  Future<
    ({
      List<({String name, double total})> rows,
      Map<String, double> monthly,
      double grand,
    })
  >
  report(int accountId, ToolDateRange r) async {
    final res = ToolSupport.unwrap(
      await _reports.getRevenueReport(
        RevenueReportRequestModel(
          mainAcID: accountId,
          startDate: r.from,
          endDate: r.toEndOfDay,
          coType: 'Monthly', // PeriodType.monthly, as the screen sends
          coEType: 1,
        ),
      ),
    );
    return (
      rows: [
        for (final a in res.accounts) (name: a.accountName, total: a.total),
      ],
      monthly: res.monthlyTotals,
      grand: res.grandTotal,
    );
  }
}

// ── get_cash_movements ─────────────────────────────────────────────────────

/// `get_cash_movements` — receipts & payments (cash status).
class CashMovementsTool implements AssistantTool {
  CashMovementsTool(
    this._reports,
    this._lookup,
    this._dashboard,
    this._currency,
  );
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final DashboardDataSource _dashboard;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_cash_movements';

  @override
  String get description =>
      'Cash status: total receipts (سندات قبض) and payments (سندات صرف) for a '
      'date range, the net, the latest vouchers and, for full-access users, '
      'the cash-on-hand balance. Use for "cash today", "الخزينة", "المقبوضات '
      'والمدفوعات", "how much cash came in". Default: today. There is no '
      'shift/drawer API — say so if asked about shifts.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': ToolDates.properties,
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.today);
    // All voucher sources (the report screen only sends the first one).
    final sources = ToolSupport.unwrap(await _lookup.getReportSources());
    final res = ToolSupport.unwrap(
      await _reports.getVouchersReport(
        EtMovementReportRequestModel(
          request: EtMovementRequest(
            startDate: ToolSupport.ymd(r.from),
            endDate: ToolSupport.ymd(r.to),
            orderByCode: false,
            isArabic: ctx.languageCode == 'ar',
          ),
          selectedEntries: [
            for (final s in sources)
              EtMovementSelectedEntry(id: s.frmNum, status: true),
          ],
        ),
      ),
    );
    final money = await _currency.resolve();
    final latest = [...res.data]..sort((a, b) => b.etDate.compareTo(a.etDate));
    final out = <String, Object?>{
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'receipts_text': money.text(res.totalReceipt),
      'payments_text': money.text(res.totalPayment),
      'net_text': money.text(res.totalReceipt - res.totalPayment),
      'voucher_count': res.data.length,
      'vouchers': [
        for (final v in latest)
          {
            'number': v.etNumber,
            'date': ToolSupport.displayDate(v.etDate),
            'type': ToolSupport.name(v.arName, v.enName, ctx.languageCode),
            'account': v.acName,
            'amount_text': money.text(v.balance),
          },
      ],
    };
    if (ctx.principal.isFullAccess) {
      final b = (await _dashboard.getBalances()).fold((_) => null, (v) => v);
      if (b != null) {
        out['cash_on_hand_text'] = money.text(b.cashOnHandParentBalance);
        out['cash_and_banks_text'] = money.text(b.sumCashBanks);
      }
    }
    return out;
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      StatsResult(
        titleKey: 'ai_assistant.card_cash',
        subtitle: '${r['from']} – ${r['to']}',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.net_text',
            value: '${r['net_text']}',
            emphasized: true,
            tone: ToolCards.signTone(r['net_text']),
          ),
          StatItem(
            labelKey: 'ai_assistant.field.receipts_text',
            value: '${r['receipts_text']}',
            tone: ResultTone.success,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.payments_text',
            value: '${r['payments_text']}',
            tone: ResultTone.danger,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.voucher_count',
            value: '${r['voucher_count']}',
          ),
          if (r['cash_on_hand_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.cash_on_hand_text',
              value: '${r['cash_on_hand_text']}',
            ),
          if (r['cash_and_banks_text'] != null)
            StatItem(
              labelKey: 'ai_assistant.field.cash_and_banks_text',
              value: '${r['cash_and_banks_text']}',
            ),
        ],
      );
}

// ── get_invoices_profit / get_items_profit ─────────────────────────────────

/// `get_invoices_profit` — profit per invoice for a range (full access).
class InvoicesProfitTool implements AssistantTool {
  InvoicesProfitTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_invoices_profit';

  @override
  String get description =>
      'Profit of sales INVOICES for a date range: totals (sales, cost, profit, '
      'discounts) and the most profitable invoices. Use for "ربح الفواتير", '
      '"invoice profit yesterday". Default: today. For profit per BRANCH use '
      'get_branch_profit; per ITEM use get_items_profit.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': ToolDates.properties,
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.fullAccess;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.today);
    final currencies = ToolSupport.unwrap(await _lookup.getCurrencies());
    final local =
        currencies.where((c) => c.rate == 1).firstOrNull ??
        currencies.firstOrNull;
    final sources = ToolSupport.unwrap(await _lookup.getBillSources());
    final res = ToolSupport.unwrap(
      await _reports.getInvoiceProfitReport(
        BillRevenueRequestModel(
          startDate: ToolSupport.ymd(r.from),
          endDate: ToolSupport.ymd(r.to),
          mode: 1, // analytical
          groupBy: 0, // none
          orderBy: 0, // date
          currencyID: local?.currencyID,
          exchangeRate: local?.rate ?? 1,
          bsrCodes: [
            for (final s in sources)
              if (s.code != 0) s.code,
          ],
          showPrepaid: true,
          language: ctx.languageCode,
        ),
      ),
    );
    final money = await _currency.resolve();
    final rows = res.rows.where((x) => !x.isSalesmanHeader).toList()
      ..sort((a, b) => b.benifit.compareTo(a.benifit));
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'sales_text': money.text(res.totalSum),
      'cost_text': money.text(res.costSum),
      'profit_text': money.text(res.benifitSum),
      'discount_text': money.text(res.discSum),
      'net_text': money.text(res.finalSum),
      'invoice_count': rows.length,
      'top_invoices': [
        for (final x in rows)
          {
            'invoice_number': x.blNo,
            'date': x.blDate,
            'customer': ToolSupport.name(x.acName, x.acEName, ctx.languageCode),
            'total_text': money.text(x.total),
            'profit_text': money.text(x.benifit),
            if (x.isReturn) 'is_return': true,
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      StatsResult(
        titleKey: 'ai_assistant.card_invoices_profit',
        subtitle: '${r['from']} – ${r['to']}',
        items: [
          StatItem(
            labelKey: 'ai_assistant.field.profit_text',
            value: '${r['profit_text']}',
            emphasized: true,
            tone: ToolCards.signTone(r['profit_text']),
          ),
          StatItem(
            labelKey: 'ai_assistant.field.sales_text',
            value: '${r['sales_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.cost_text',
            value: '${r['cost_text']}',
          ),
          StatItem(
            labelKey: 'ai_assistant.field.discount_text',
            value: '${r['discount_text']}',
            tone: ResultTone.danger,
          ),
          StatItem(
            labelKey: 'ai_assistant.field.invoice_count',
            value: '${r['invoice_count']}',
          ),
        ],
      );
}

/// `get_items_profit` — profit per product for a range (full access).
class ItemsProfitTool implements AssistantTool {
  ItemsProfitTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_items_profit';

  @override
  String get description =>
      'Profit per PRODUCT for a date range: most profitable items with '
      'quantity sold, sales value and profit, plus totals. Use for "أكثر '
      'الأصناف ربحاً", "most profitable items this month". Default: this '
      'month. For best sellers by quantity use get_top_selling_items.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': ToolDates.properties,
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.fullAccess;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final branches = ToolSupport.unwrap(await _lookup.getBranches())
        .where((b) => !b.deactivated && ctx.principal.isBranchAllowed(b.id))
        .map((b) => b.id)
        .toList();
    final res = ToolSupport.unwrap(
      await _reports.getItemProfitReport(
        ItemProfitRequestModel(
          // Local start/end of the range (the screen's UTC "now" start can
          // produce an empty or inverted range — not reproduced here).
          startDate: r.from.toIso8601String(),
          endDate: r.toEndOfDay.toIso8601String(),
          branchIds: branches,
          payTypes: const [],
          bsrCodes: const [],
          priceTypeIndex: 0,
          costTypeIndex: 0,
          showReturn: false,
          showWithoutCustomer: false,
          showCustomerBranch: false,
          filterCostZero: false,
          filterCostEqSale: false,
          filterCostBigSale: false,
          language: ctx.languageCode,
        ),
      ),
    );
    // Aggregate items across bills (app-side).
    final agg = <String, ({double qty, double total, double profit})>{};
    for (final g in res.branchGroups) {
      for (final bill in g.bills) {
        for (final it in bill.items) {
          final n = ToolSupport.name(it.matName, it.matEName, ctx.languageCode);
          final p = agg[n] ?? (qty: 0.0, total: 0.0, profit: 0.0);
          agg[n] = (
            qty: p.qty + it.qty,
            total: p.total + it.total,
            profit: p.profit + it.profit,
          );
        }
      }
    }
    final money = await _currency.resolve();
    final items = agg.entries.toList()
      ..sort((a, b) => b.value.profit.compareTo(a.value.profit));
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'total_sales_text': money.text(res.totalValue),
      'total_cost_text': money.text(res.totalCost),
      'total_profit_text': money.text(res.totalProfit),
      'items': [
        for (final e in items)
          {
            'name': e.key,
            'quantity': e.value.qty,
            'sales_text': money.text(e.value.total),
            'profit_text': money.text(e.value.profit),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_items_profit',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return ListResult(
      titleKey: 'ai_assistant.card_items_profit',
      ranked: true,
      rows: [
        for (final i in rows)
          ListRow(
            icon: ResultIcon.chart,
            title: '${i['name']}',
            subtitle: ListRowText.key('ai_assistant.row_sold_value', {
              'n': ToolCards.qty(i['quantity']),
              'value': '${i['sales_text']}',
            }),
            value: '${i['profit_text']}',
          ),
      ],
    );
  }
}

// ── get_item_movement / get_stock_balance ──────────────────────────────────

Future<({String id, String name})> _resolveProduct(
  ReportsLookupDataSource lookup,
  String query,
  String languageCode,
) async {
  final list = ToolSupport.unwrap(await lookup.getProducts(search: query));
  final p = pickOne(
    list,
    query,
    parameter: 'product_name',
    names: (p) => [p.mtName, p.mteName],
    label: (p) => ToolSupport.name(p.mtName, p.mteName, languageCode),
    detail: (p) => ToolSupport.name(p.groupName, p.groupEName, languageCode),
    prefiltered: true,
  );
  return (
    id: p.mtid,
    name: ToolSupport.name(p.mtName, p.mteName, languageCode),
  );
}

/// `get_item_movement` — in/out movements of ONE product.
class ItemMovementTool implements AssistantTool {
  ItemMovementTool(this._reports, this._lookup);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;

  @override
  String get name => 'get_item_movement';

  @override
  String get description =>
      'Movement history of ONE product over a date range: quantity in, '
      'quantity out, closing balance and the latest movements (sales, '
      'purchases, transfers). Use for "حركة صنف السكر", "how many sugar did we '
      'sell this month", "item movement". Requires a product name. Default: '
      'this month. For current stock / price lookups use search_products.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'product_name': {
        'type': 'string',
        'description': 'Product name, part of it, or code.',
        'minLength': 2,
        'maxLength': 60,
      },
      ...ToolDates.properties,
    },
    'required': ['product_name'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final product = await _resolveProduct(
      _lookup,
      args['product_name'] as String,
      ctx.languageCode,
    );
    final res = ToolSupport.unwrap(
      await _reports.getItemMovementReport(
        ItemMovementRequestModel.create(
          fromDate: r.from,
          toDate: r.toEndOfDay,
          materialId: product.id,
          sources: const [],
          // Same option flags the report screen sends.
          isGroup: false,
          zeroValueOnly: false,
          showQtyPrevBalance: false,
          isMaterialMotionAnalysis: false,
          isPriceRelatedTotalWeight: false,
          isCustomerMaterialMotion: false,
          showSerials: false,
          expireDate: false,
          explanationItem: false,
          maxPurchaseFromAdditions: false,
          arabic: ctx.languageCode == 'ar',
        ),
      ),
    );
    final item = res.items.firstOrNull;
    if (item == null) {
      return {
        'product': product.name,
        'from': ToolSupport.displayDate(r.from),
        'to': ToolSupport.displayDate(r.to),
        'movements': const [],
      };
    }
    return {
      'product': product.name,
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'quantity_in': item.totalInQty ?? 0,
      'quantity_out': item.totalOutQty ?? 0,
      'closing_balance': item.finalBalance ?? 0,
      'movements': [
        for (final row in item.rows.reversed)
          {
            'date': row.date,
            'document': row.billName,
            if (row.number != null) 'number': row.number,
            'quantity': row.qty1 ?? 0,
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['movements']);
    if (rows.isEmpty && r['closing_balance'] == null) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_item_movement',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return EntityResult(
      titleKey: 'ai_assistant.card_item_movement',
      heading: '${r['product']}',
      icon: ResultIcon.product,
      fields: [
        StatItem(
          labelKey: 'ai_assistant.field.quantity_in',
          value: ToolCards.qty(r['quantity_in']),
          tone: ResultTone.success,
        ),
        StatItem(
          labelKey: 'ai_assistant.field.quantity_out',
          value: ToolCards.qty(r['quantity_out']),
          tone: ResultTone.danger,
        ),
        StatItem(
          labelKey: 'ai_assistant.field.closing_balance',
          value: ToolCards.qty(r['closing_balance']),
          emphasized: true,
        ),
      ],
      table: rows.isEmpty
          ? null
          : TableResult(
              titleKey: 'ai_assistant.card_latest_movements',
              columnKeys: const [
                'ai_assistant.col_document',
                'ai_assistant.col_date',
                'ai_assistant.col_qty',
              ],
              numericColumns: const {2},
              rows: [
                for (final m in rows)
                  [
                    '${m['document']}${m['number'] == null ? '' : ' #${m['number']}'}',
                    '${m['date']}',
                    ToolCards.qty(m['quantity']),
                  ],
              ],
            ),
    );
  }
}

/// `get_stock_balance` — period stock balance report (opening/in/out/closing).
class StockBalanceTool implements AssistantTool {
  StockBalanceTool(this._reports, this._lookup, this._currency);
  final MainReportsDataSource _reports;
  final ReportsLookupDataSource _lookup;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_stock_balance';

  @override
  String get description =>
      'Inventory balance report for a period: opening quantity, quantity in, '
      'quantity out and closing quantity per item (optionally for one product), '
      'with stock value for full-access users. Use for "رصيد المخزون", '
      '"inventory balance this month", "جرد". Default: this month. For a quick '
      '"do we have X / price of X" use search_products; for items running out '
      'use get_low_stock_items.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'product_name': {
        'type': 'string',
        'description': 'Optional product name to limit the report to one item.',
        'maxLength': 60,
      },
      ...ToolDates.properties,
    },
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final query = args['product_name'] as String?;
    final product = query == null
        ? null
        : await _resolveProduct(_lookup, query, ctx.languageCode);
    final res = ToolSupport.unwrap(
      await _reports.getItemMovementBalanceReport(
        ItemMovementBalanceRequestModel.create(
          fromDate: r.from,
          toDate: r.to,
          materialId: product?.id ?? '',
          arabic: ctx.languageCode == 'ar',
        ),
      ),
    );
    final full = ctx.principal.isFullAccess;
    final money = full ? await _currency.resolve() : null;
    final rows = res.rows.where((x) => !x.isGroupHeader).toList()
      ..sort((a, b) => a.afRasid.compareTo(b.afRasid));
    return {
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      if (product != null) 'product': product.name,
      'item_count': rows.length,
      'items': [
        for (final x in rows)
          {
            'name': ToolSupport.name(x.mtName, x.mtEName, ctx.languageCode),
            'opening': x.bRasid,
            'in': x.matEnt,
            'out': x.matOut,
            'closing': x.afRasid,
            if (money != null) 'closing_value_text': money.text(x.afTotal),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['items']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_stock_balance',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return TableResult(
      titleKey: 'ai_assistant.card_stock_balance',
      titleArgs: {'from': '${r['from']}', 'to': '${r['to']}'},
      columnKeys: const [
        'ai_assistant.col_item',
        'ai_assistant.col_in',
        'ai_assistant.col_out',
        'ai_assistant.col_closing',
      ],
      numericColumns: const {1, 2, 3},
      rows: [
        for (final i in rows)
          [
            '${i['name']}',
            ToolCards.qty(i['in']),
            ToolCards.qty(i['out']),
            ToolCards.qty(i['closing']),
          ],
      ],
    );
  }
}

// ── customers ──────────────────────────────────────────────────────────────

/// `get_customer_statement` — account statement of ONE customer/supplier.
class CustomerStatementTool implements AssistantTool {
  CustomerStatementTool(
    this._accounts,
    this._statement,
    this._sources,
    this._currency,
  );
  final CustomerSupplierDataSource _accounts;
  final CustomerStatementDataSource _statement;
  final CustomerAccountReportSourceDataSource _sources;
  final LocalCurrencyResolver _currency;

  @override
  String get name => 'get_customer_statement';

  @override
  String get description =>
      'Account statement (كشف حساب) of ONE customer or supplier for a date '
      'range: each document with debit, credit and running balance. Use for '
      '"كشف حساب العميل أحمد", "statement of customer X this month". Requires '
      'the account name. Default: this month. For just the current balance use '
      'search_customers.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'account_name': {
        'type': 'string',
        'description':
            'Customer or supplier name (or part of it) or account code.',
        'minLength': 2,
        'maxLength': 60,
      },
      ...ToolDates.properties,
    },
    'required': ['account_name'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final r = resolveToolRange(args, ctx, DefaultFrom.monthStart);
    final q = args['account_name'] as String;
    // Several matches → the user chooses (name + code / masked phone).
    final acc = pickOne(
      ToolSupport.unwrap(await _accounts.getCustomerSuppliers()),
      q,
      parameter: 'account_name',
      names: (a) => [a.acName, a.acEName],
      code: (a) => a.acCode,
      label: (a) => ToolSupport.name(a.acName, a.acEName, ctx.languageCode),
      detail: (a) => [
        if ((a.acCode ?? '').isNotEmpty) a.acCode!,
        ?ToolSupport.maskPhone(a.phone1),
      ].join(' · '),
    );
    final sources = (await _sources.getReportSources()).fold(
      (_) => const <stmt.ReportSourceModel>[],
      (l) => [
        for (final s in l)
          if (s.checked)
            stmt.ReportSourceModel(value: s.value, text: s.text, checked: true),
      ],
    );
    final res = ToolSupport.unwrap(
      await _statement.getReport(
        stmt.CustomerStatementRequestModel.create(
          fromAccountId: '${acc.acId}',
          toAccountId: '${acc.acId}',
          fromDate: r.from,
          toDate: r.to,
          currencyId: '1',
          cultureName: ctx.languageCode,
          reportSources: sources.isEmpty ? null : sources,
        ),
      ),
    );
    final money = await _currency.resolve();
    final lines = [for (final a in res) ...a.customerAccountsReportResultDtos];
    String m(String? s) =>
        s == null || s.trim().isEmpty ? '' : _moneyFromServer(s, money);
    return {
      'account': ToolSupport.name(acc.acName, acc.acEName, ctx.languageCode),
      'from': ToolSupport.displayDate(r.from),
      'to': ToolSupport.displayDate(r.to),
      'line_count': lines.length,
      if (lines.isNotEmpty) 'closing_balance_text': m(lines.last.balance),
      'lines': [
        for (final l in lines.reversed)
          {
            'date': l.date ?? '',
            'document': '${l.billName ?? l.document ?? ''}',
            'debit_text': m(l.debit),
            'credit_text': m(l.credit),
            'balance_text': m(l.balance),
          },
      ],
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final rows = ToolCards.maps(r['lines']);
    if (rows.isEmpty) {
      return const EmptyResult(
        titleKey: 'ai_assistant.card_statement',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return EntityResult(
      titleKey: 'ai_assistant.card_statement',
      heading: '${r['account']}',
      icon: ResultIcon.customer,
      fields: [
        StatItem(
          labelKey: 'ai_assistant.field.period',
          value: '${r['from']} – ${r['to']}',
        ),
        if (r['closing_balance_text'] != null)
          StatItem(
            labelKey: 'ai_assistant.field.closing_balance_text',
            value: '${r['closing_balance_text']}',
            emphasized: true,
          ),
      ],
      table: TableResult(
        titleKey: 'ai_assistant.card_statement_lines',
        columnKeys: const [
          'ai_assistant.col_document',
          'ai_assistant.col_debit',
          'ai_assistant.col_credit',
          'ai_assistant.col_balance',
        ],
        numericColumns: const {1, 2, 3},
        rows: [
          for (final l in rows)
            [
              '${l['document']}',
              '${l['debit_text']}',
              '${l['credit_text']}',
              '${l['balance_text']}',
            ],
        ],
      ),
    );
  }
}

/// `get_customer_invoices` — invoices of one customer.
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

/// `get_customer_balances` — biggest customer/supplier balances.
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

// ── get_store_setup ────────────────────────────────────────────────────────

/// `get_store_setup` — branches, stores, payment methods, currencies, categories.
class StoreSetupTool implements AssistantTool {
  StoreSetupTool(this._branches, this._lookup, this._payWays, this._categories);
  final BranchDataSource _branches;
  final ReportsLookupDataSource _lookup;
  final PayWaysDataSource _payWays;
  final CategoryDataSource _categories;

  @override
  String get name => 'get_store_setup';

  @override
  String get description =>
      'Lists the business setup: branches, stores/warehouses, payment '
      'methods, currencies or product categories (names only). Use for "كام '
      'فرع عندنا", "what payment methods do we accept", "list categories". '
      'Not for figures.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'kind': {
        'type': 'string',
        'description': 'What to list.',
        'enum': [
          'branches',
          'stores',
          'payment_methods',
          'currencies',
          'categories',
        ],
      },
    },
    'required': ['kind'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final lang = ctx.languageCode;
    final kind = args['kind'] as String;
    final List<String> names = switch (kind) {
      'branches' => [
        for (final b in ToolSupport.unwrap(await _branches.getBranches()))
          if (!b.deactivated && ctx.principal.isBranchAllowed(b.branchId))
            ToolSupport.name(b.branchArName, b.branchEnName, lang),
      ],
      'stores' => [
        for (final s in ToolSupport.unwrap(await _lookup.getStores()))
          if (!s.stoped)
            ToolSupport.name(s.codeAndArabicName, s.codeAndEnglishName, lang),
      ],
      'payment_methods' => [
        for (final p in ToolSupport.unwrap(await _payWays.getPayWays()))
          if (p.showInSales) ToolSupport.name(p.arName, p.enName, lang),
      ],
      'currencies' => [
        for (final c in ToolSupport.unwrap(await _lookup.getCurrencies()))
          '${ToolSupport.name(c.currencyName, c.currencyEName, lang)} (${c.currencySymbol.trim()})',
      ],
      _ => [
        for (final c in ToolSupport.unwrap(
          await _categories.getMainCategories(),
        ))
          ToolSupport.name(c.categoryArName, c.categoryEnName, lang),
      ],
    };
    final clean = names.where((n) => n.trim().isNotEmpty).toList();
    return {'kind': kind, 'count': clean.length, 'names': clean};
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final names = (r['names'] as List? ?? const []).cast<Object?>();
    final kind = '${r['kind']}';
    if (names.isEmpty) {
      return EmptyResult(titleKey: 'ai_assistant.card_setup_$kind');
    }
    final icon = switch (kind) {
      'branches' => ResultIcon.branch,
      'stores' => ResultIcon.store,
      'payment_methods' => ResultIcon.payment,
      'currencies' => ResultIcon.money,
      _ => ResultIcon.category,
    };
    return ListResult(
      titleKey: 'ai_assistant.card_setup_$kind',
      titleArgs: {'count': '${r['count']}'},
      totalCount: r['count'] as int?,
      rows: [for (final n in names) ListRow(icon: icon, title: '$n')],
    );
  }
}
