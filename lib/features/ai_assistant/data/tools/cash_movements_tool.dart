import '../../../home/home_imports.dart' show DashboardDataSource;
import '../../../main_reports/receipts_and_payments_movement_report/data/models/et_movement_request_model.dart';
import '../../../main_reports/shared/data/datasources/reports_data_source.dart';
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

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
