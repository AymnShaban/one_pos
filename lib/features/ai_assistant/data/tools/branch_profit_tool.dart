import '../../../main_reports/branch_profit_report/data/models/branch_profit_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_cards.dart';
import 'local_currency_resolver.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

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
