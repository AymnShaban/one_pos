import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';
import 'branch_profit_document_data.dart';

class BranchProfitDocument extends StatelessWidget {
  const BranchProfitDocument({
    super.key,
    required this.doc,
    required this.data,
  });

  final DocumentContext doc;

  final BranchProfitDocumentData data;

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
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'branch_profit.title'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        _row('document_printing.records_count'.tr(), '${data.count}'),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.summary'.tr(),
        ),
        ...List.generate(
          data.summary.length,
          (i) =>
              _row(data.summary[i].label, data.summary[i].value, bold: i == 0),
        ),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        if (data.lines.isNotEmpty)
          doc.isThermal
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: data.lines.map(_lineBlock).toList(),
                )
              : _linesTable(),
        if (data.analysis.isNotEmpty) _analysisTable(),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _lineBlock(BranchProfitLine l) {
    final t = doc.type;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.name, style: t.bodyBold),
          if (l.period.isNotEmpty) Text(l.period, style: t.smallStyle),
          _row('branch_profit.sales'.tr(), l.sales),
          _row('branch_profit.cost'.tr(), l.cost),
          _row('branch_profit.gross_profit'.tr(), l.gross),
          _row('branch_profit.expense'.tr(), l.expenses),
          _row(
            (l.isLoss ? 'branch_profit.loss' : 'branch_profit.net_profit').tr(),
            l.net,
            bold: true,
          ),
          _row('branch_profit.net_margin'.tr(), l.margin),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }

  Widget _linesTable() => DocumentTable(
    context: doc,
    columns: [
      DocumentColumn('branch'.tr(), flex: 4),
      DocumentColumn('period'.tr(), flex: 2),
      DocumentColumn('branch_profit.sales'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.cost'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.gross_profit'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.expense'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.net_profit'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.net_margin'.tr(), flex: 2, numeric: true),
    ],
    rows: data.lines
        .map(
          (l) => [
            l.name,
            l.period,
            l.sales,
            l.cost,
            l.gross,
            l.expenses,
            l.net,
            l.margin,
          ],
        )
        .toList(),
  );

  Widget _analysisTable() => DocumentTable(
    context: doc,
    columns: [
      DocumentColumn('account'.tr(), flex: doc.isThermal ? 4 : 6),
      DocumentColumn('branch_profit.debit'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.credit'.tr(), flex: 3, numeric: true),
      DocumentColumn('branch_profit.balance'.tr(), flex: 3, numeric: true),
    ],
    rows: data.analysis
        .map(
          (a) => [
            a.period.isEmpty ? a.label : '${a.label}\n${a.period}',
            a.debit,
            a.credit,
            a.balance,
          ],
        )
        .toList(),
  );
}
