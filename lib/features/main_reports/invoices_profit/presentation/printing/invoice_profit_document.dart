import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';
import 'invoice_profit_document_data.dart';

class InvoiceProfitDocument extends StatelessWidget {
  const InvoiceProfitDocument({
    super.key,
    required this.doc,
    required this.data,
  });

  final DocumentContext doc;

  final InvoiceProfitDocumentData data;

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
          title: 'invoice_profits'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        if (data.invoiceDates.isNotEmpty)
          DocumentInfoRow(
            context: doc,
            label: 'document_printing.invoice_dates'.tr(),
            value: data.invoiceDates,
            numeric: true,
            small: true,
          ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        _row('document_printing.records_count'.tr(), '${data.lines.length}'),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.summary'.tr(),
        ),
        ...data.summary.map((s) => _row(s.label, s.value, bold: true)),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        if (!data.isEmpty)
          doc.isThermal
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: data.lines.map(_block).toList(),
                )
              : _table(),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _block(InvoiceProfitLine l) {
    final t = doc.type;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('${l.type}  #${l.number}', style: t.bodyBold),
              ),
              DocumentNumber(l.total, style: t.bodyBold),
            ],
          ),
          Text(l.date, style: t.smallStyle, textDirection: TextDirection.ltr),
          if (l.customer.isNotEmpty) Text(l.customer, style: t.bodyStyle),
          ...l.details.map(
            (d) => DocumentInfoRow(
              context: doc,
              label: d.label,
              value: d.value,
              numeric: true,
              small: true,
            ),
          ),
          _row('profits'.tr(), l.profit),
          _row('net_profit'.tr(), l.netProfit, bold: true),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }

  Widget _table() => DocumentTable(
    context: doc,
    columns: [
      DocumentColumn('bill_no'.tr(), numeric: true),
      DocumentColumn('date'.tr(), flex: 3),
      DocumentColumn('customer_name'.tr(), flex: 5),
      DocumentColumn('total'.tr(), flex: 3, numeric: true),
      DocumentColumn('cost'.tr(), flex: 3, numeric: true),
      DocumentColumn('profits'.tr(), flex: 3, numeric: true),
      DocumentColumn('net_profit'.tr(), flex: 3, numeric: true),
    ],
    rows: data.lines
        .map(
          (l) => [
            l.number,
            l.date,
            l.isReturn ? '${l.customer} (${'return'.tr()})' : l.customer,
            l.total,
            l.cost,
            l.profit,
            l.netProfit,
          ],
        )
        .toList(),
  );
}
