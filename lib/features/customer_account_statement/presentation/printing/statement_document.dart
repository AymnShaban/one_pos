import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../document_printing/document_printing_imports.dart';
import '../../../main_reports/shared/printing/report_print_helpers.dart';

class StatementAccountSection {
  const StatementAccountSection({
    required this.name,
    required this.code,
    required this.phone,
    required this.opening,
    required this.closing,
    required this.totals,
    required this.rows,
  });

  final String name;
  final String code;
  final String phone;
  final String opening;
  final String closing;
  final List<DocumentFilterEntry> totals;
  final List<List<String>> rows;
}

class StatementDocumentData {
  const StatementDocumentData({required this.filters, required this.accounts});

  final DocumentReportFilters filters;
  final List<StatementAccountSection> accounts;

  bool get isEmpty => accounts.every((a) => a.rows.isEmpty);
}

class StatementDocument extends StatelessWidget {
  const StatementDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final StatementDocumentData data;

  DocumentInfoRow _row(String label, String value, {bool bold = false}) =>
      DocumentInfoRow(
        context: doc,
        label: label,
        value: value,
        numeric: true,
        bold: bold,
      );

  @override
  Widget build(BuildContext context) {
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'client_statement'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        _row(
          'document_printing.accounts_count'.tr(),
          '${data.accounts.length}',
        ),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        ...data.accounts.map(_account),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _account(StatementAccountSection a) {
    final t = doc.type;
    final wide = !doc.isThermal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: t.gap),
        DocumentDivider(context: doc, solid: true),
        DocumentSectionTitle(context: doc, text: a.name),
        if (a.code.isNotEmpty || a.phone.isNotEmpty)
          Text(
            [a.code, a.phone].where((s) => s.isNotEmpty).join('  •  '),
            style: t.smallStyle,
            textDirection: TextDirection.ltr,
          ),
        _row('opening_balance'.tr(), a.opening, bold: true),
        if (a.rows.isNotEmpty)
          DocumentTable(
            context: doc,
            columns: [
              DocumentColumn('doc_no'.tr(), flex: wide ? 3 : 4),
              if (wide) DocumentColumn('notes'.tr(), flex: 5),
              DocumentColumn('debit'.tr(), flex: 3, numeric: true),
              DocumentColumn('credit'.tr(), flex: 3, numeric: true),
              DocumentColumn('balance'.tr(), flex: 3, numeric: true),
            ],
            rows: a.rows
                .map((r) => [r[0], if (wide) r[1], r[2], r[3], r[4]])
                .toList(),
          ),
        ...a.totals.map((e) => _row(e.label, e.value)),
        _row('closing_balance'.tr(), a.closing, bold: true),
      ],
    );
  }
}
