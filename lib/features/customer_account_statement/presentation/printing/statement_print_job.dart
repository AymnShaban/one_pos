import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../document_printing/document_printing_imports.dart';
import '../../data/models/customer_account_response_model.dart';
import '../widgets/statement_account_switcher.dart';
import '../widgets/statement_formatters.dart';
import 'statement_document.dart';

class StatementPrintJob {
  const StatementPrintJob._();

  static const _c = StatementFormatters.currency;

  static StatementAccountSection _section(
    CustomerAccountStatementResponseModel account,
    bool isAr,
  ) {
    final items = account.customerAccountsReportResultDtos;
    final totals = StatementTotals.fromItems(items);
    const e = DocumentReportFilters.entry;
    return StatementAccountSection(
      name: statementAccountName(account, isAr),
      code: account.acCode ?? '',
      phone: account.txtPhone ?? '',
      opening: _c(totals.openingBalance),
      closing: _c(totals.closingBalance),
      totals: [
        e('transactions', '${totals.count}'),
        e('total_debit', _c(totals.totalDebit)),
        e('total_credit', _c(totals.totalCredit)),
        e('net_movement', _c(totals.netMovement)),
      ],
      rows: items.map((item) {
        final entry = StatementEntry.fromItem(item);
        final opening = item.notes?.contains('الرصــــيد الســــابق') ?? false;
        final doc = opening ? 'opening_balance'.tr() : (item.document ?? '-');
        return [
          [doc, if (entry.dateText != null) entry.dateText!].join('\n'),
          opening ? '' : (item.notes ?? ''),
          _c(entry.debit),
          _c(entry.credit),
          _c(entry.balance),
        ];
      }).toList(),
    );
  }

  static StatementDocumentData data(
    List<CustomerAccountStatementResponseModel> statements,
    DocumentReportFilters filters, {
    required bool isAr,
  }) => StatementDocumentData(
    filters: filters,
    accounts: statements.map((a) => _section(a, isAr)).toList(),
  );

  static DocumentPrintJob build(
    DocumentContext doc, {
    required List<CustomerAccountStatementResponseModel> statements,
    required DocumentReportFilters filters,
  }) {
    final d = data(statements, filters, isAr: doc.isAr);
    return DocumentPrintJob(
      type: PrintableDocumentType.accountStatementReport,
      context: doc,
      reference: '${filters.period}:${Object.hashAll(statements)}',
      isEmpty: d.isEmpty,
      builder: (c) => StatementDocument(doc: c, data: d),
    );
  }

  static DocumentReportFilters filters({
    required DateTime fromDate,
    required DateTime toDate,
    String? mainAccount,
    String? fromAccount,
    String? toAccount,
    List<String> sources = const [],
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      DocumentReportFilters.entry('main_account', mainAccount),
      DocumentReportFilters.entry('from_customer', fromAccount),
      DocumentReportFilters.entry('to_customer', toAccount),
      DocumentReportFilters.entry('report_source', sources.join(', ')),
    ]),
  );
}
