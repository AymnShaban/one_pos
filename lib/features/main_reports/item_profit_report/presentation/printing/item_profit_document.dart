import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';
import 'item_profit_document_data.dart';

class ItemProfitDocument extends StatelessWidget {
  const ItemProfitDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final ItemProfitDocumentData data;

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
          title: 'item_profit_results'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        _row('document_printing.records_count'.tr(), '${data.bills.length}'),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.summary'.tr(),
        ),
        ...data.summary.map((s) => _row(s.label, s.value, bold: true)),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        ...data.bills.map(_bill),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _bill(ItemProfitBillLine b) {
    final t = doc.type;
    final wide = !doc.isThermal;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${'bill_no'.tr()} #${b.number}  •  ${b.kind}',
                  style: t.bodyBold,
                ),
              ),
              DocumentNumber(b.value, style: t.bodyBold),
            ],
          ),
          Text(
            '${DocumentDates.isolate(b.date)}  •  ${b.customer}',
            style: t.smallStyle,
          ),
          if (b.items.isNotEmpty)
            DocumentTable(
              context: doc,
              columns: [
                DocumentColumn('items'.tr(), flex: wide ? 6 : 4),
                DocumentColumn('qty'.tr(), flex: 3, numeric: true),
                if (wide) DocumentColumn('price'.tr(), flex: 3, numeric: true),
                if (wide)
                  DocumentColumn('cost_price'.tr(), flex: 3, numeric: true),
                if (wide)
                  DocumentColumn('discount'.tr(), flex: 2, numeric: true),
                DocumentColumn('total'.tr(), flex: 3, numeric: true),
                DocumentColumn('profit'.tr(), flex: 3, numeric: true),
              ],
              rows: b.items
                  .map(
                    (i) => [
                      i.notes.isEmpty ? i.name : '${i.name}\n${i.notes}',
                      i.quantity,
                      if (wide) i.price,
                      if (wide) i.costPrice,
                      if (wide) i.discount,
                      i.total,
                      i.profit,
                    ],
                  )
                  .toList(),
            ),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }
}
