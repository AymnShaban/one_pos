import '../../../customer_account_statement/customer_account_imports.dart'
    show
        CustomerSupplierDataSource,
        CustomerStatementDataSource,
        CustomerAccountReportSourceDataSource;
import '../../../customer_account_statement/data/models/report_source_request_model.dart'
    as stmt
    show CustomerStatementRequestModel, ReportSourceModel;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'local_currency_resolver.dart';
import 'tool_cards.dart';
import 'tool_dates.dart';
import 'tool_support.dart';
import '../../../../core/localization/app_languages.dart';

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
          cultureName: AppLanguages.backendCode(ctx.languageCode),
          reportSources: sources.isEmpty ? null : sources,
        ),
      ),
    );
    final money = await _currency.resolve();
    final lines = [for (final a in res) ...a.customerAccountsReportResultDtos];
    String m(String? s) =>
        s == null || s.trim().isEmpty ? '' : moneyFromServer(s, money);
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
