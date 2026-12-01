import '../../../main_reports/expense_analysis/data/models/expense_report_request_model.dart';
import '../../../main_reports/revenue_analysis/data/models/revenue_report_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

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
          coType: 'Monthly',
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
