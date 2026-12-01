import '../../../main_reports/invoices_profit/data/models/invoice_profit_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';
import '../../../../core/localization/app_languages.dart';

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
          mode: 1,
          groupBy: 0,
          orderBy: 0,
          currencyID: local?.currencyID,
          exchangeRate: local?.rate ?? 1,
          bsrCodes: [
            for (final s in sources)
              if (s.code != 0) s.code,
          ],
          showPrepaid: true,
          language: AppLanguages.backendCode(ctx.languageCode),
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
