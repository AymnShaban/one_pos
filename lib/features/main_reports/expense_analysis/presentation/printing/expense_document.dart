import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';

class ExpenseAccountLine {
  const ExpenseAccountLine({
    required this.name,
    required this.total,
    required this.months,
  });

  final String name;
  final String total;
  final List<DocumentFilterEntry> months;
}

class ExpenseDocumentData {
  const ExpenseDocumentData({
    required this.filters,
    required this.dataMonths,
    required this.grandTotal,
    required this.monthlyTotals,
    required this.accounts,
  });

  final DocumentReportFilters filters;
  final String dataMonths;
  final String grandTotal;
  final List<DocumentFilterEntry> monthlyTotals;
  final List<ExpenseAccountLine> accounts;

  bool get isEmpty => accounts.isEmpty;
}

class ExpenseDocument extends StatelessWidget {
  const ExpenseDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final ExpenseDocumentData data;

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
    final t = doc.type;
    final wide = !doc.isThermal;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'expense_analysis_monthly'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        if (data.dataMonths.isNotEmpty)
          DocumentInfoRow(
            context: doc,
            label: 'document_printing.data_months'.tr(),
            value: data.dataMonths,
            small: true,
          ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        _row('document_printing.records_count'.tr(), '${data.accounts.length}'),
        _row('total_expenses'.tr(), data.grandTotal, bold: true),
        if (data.monthlyTotals.isNotEmpty) ...[
          DocumentSectionTitle(
            context: doc,
            text: 'document_printing.monthly_totals'.tr(),
          ),
          DocumentTable(
            context: doc,
            columns: [
              DocumentColumn('document_printing.month'.tr(), flex: 3),
              DocumentColumn('total'.tr(), flex: 3, numeric: true),
            ],
            rows: data.monthlyTotals.map((m) => [m.label, m.value]).toList(),
          ),
        ],
        SizedBox(height: t.gap),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        if (wide && !data.isEmpty)
          DocumentTable(
            context: doc,
            columns: [
              DocumentColumn('account'.tr(), flex: 5),
              DocumentColumn(
                'document_printing.months_breakdown'.tr(),
                flex: 6,
              ),
              DocumentColumn('total'.tr(), flex: 3, numeric: true),
            ],
            rows: data.accounts
                .map(
                  (a) => [
                    a.name,
                    a.months.map((m) => '${m.label}: ${m.value}').join('\n'),
                    a.total,
                  ],
                )
                .toList(),
          ),
        if (!wide) ...data.accounts.map(_account),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _account(ExpenseAccountLine a) {
    final t = doc.type;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(a.name, a.total, bold: true),
          ...a.months.map(
            (m) => DocumentInfoRow(
              context: doc,
              label: m.label,
              value: m.value,
              numeric: true,
              small: true,
            ),
          ),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }
}
