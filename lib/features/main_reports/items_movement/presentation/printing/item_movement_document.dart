import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';

class ItemMovementItemLine {
  const ItemMovementItemLine({
    required this.name,
    required this.code,
    required this.stats,
    required this.rows,
  });

  final String name;
  final String code;
  final List<DocumentFilterEntry> stats;
  final List<List<String>> rows;
}

class ItemMovementDocumentData {
  const ItemMovementDocumentData({
    required this.filters,
    required this.summary,
    required this.items,
  });

  final DocumentReportFilters filters;
  final List<DocumentFilterEntry> summary;
  final List<ItemMovementItemLine> items;

  bool get isEmpty => items.isEmpty;
}

class ItemMovementDocument extends StatelessWidget {
  const ItemMovementDocument({
    super.key,
    required this.doc,
    required this.data,
  });

  final DocumentContext doc;

  final ItemMovementDocumentData data;

  DocumentInfoRow _row(
    String label,
    String value, {
    bool bold = false,
    bool small = false,
  }) => DocumentInfoRow(
    context: doc,
    label: label,
    value: value,
    numeric: true,
    bold: bold,
    small: small,
  );

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'item_movement_report'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.summary'.tr(),
        ),
        ...data.summary.map((s) => _row(s.label, s.value, bold: true)),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        ...data.items.map(_item),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _item(ItemMovementItemLine item) {
    final t = doc.type;
    final wide = !doc.isThermal;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(item.name, style: t.headingStyle),
          Text('${'code'.tr()}: ${item.code}', style: t.smallStyle),
          ...item.stats.map((s) => _row(s.label, s.value, small: true)),
          if (item.rows.isNotEmpty)
            DocumentTable(
              context: doc,
              columns: [
                DocumentColumn('document_printing.document'.tr(), flex: 5),
                if (wide) DocumentColumn('store'.tr(), flex: 3),
                if (wide) DocumentColumn('customer'.tr(), flex: 4),
                DocumentColumn('in'.tr(), flex: 3, numeric: true),
                DocumentColumn('out'.tr(), flex: 3, numeric: true),
                DocumentColumn('balance'.tr(), flex: 3, numeric: true),
              ],
              rows: item.rows
                  .map(
                    (r) => [
                      r[0],
                      if (wide) r[1],
                      if (wide) r[2],
                      r[3],
                      r[4],
                      r[5],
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
