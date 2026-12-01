import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';

class ItemBalanceLine {
  const ItemBalanceLine({
    required this.name,
    this.barcode = '',
    this.isGroup = false,
    this.quantities = const [],
    this.costs = const [],
    this.totals = const [],
  });

  final String name;
  final String barcode;
  final bool isGroup;
  final List<String> quantities;
  final List<String> costs;
  final List<String> totals;
}

class ItemBalanceDocumentData {
  const ItemBalanceDocumentData({
    required this.filters,
    required this.summary,
    required this.lines,
  });

  final DocumentReportFilters filters;
  final List<DocumentFilterEntry> summary;
  final List<ItemBalanceLine> lines;

  bool get isEmpty => lines.every((l) => l.isGroup);
}

class ItemBalanceDocument extends StatelessWidget {
  const ItemBalanceDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final ItemBalanceDocumentData data;

  List<DocumentColumn> get _columns => [
    const DocumentColumn('', flex: 3),
    DocumentColumn('opening'.tr(), flex: 3, numeric: true),
    DocumentColumn('incoming'.tr(), flex: 3, numeric: true),
    DocumentColumn('outgoing'.tr(), flex: 3, numeric: true),
    DocumentColumn('balance'.tr(), flex: 3, numeric: true),
  ];

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'item_movement_balance_report'.tr(),
          subtitle: ReportPrintHelpers.periodLine(data.filters.period),
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.summary'.tr(),
        ),
        ...data.summary.map(
          (s) => DocumentInfoRow(
            context: doc,
            label: s.label,
            value: s.value,
            numeric: true,
            bold: true,
          ),
        ),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        ...data.lines.map(_line),
        DocumentFooter(context: doc),
      ],
    );
  }

  Widget _line(ItemBalanceLine l) {
    final t = doc.type;
    if (l.isGroup) {
      return DocumentSectionTitle(
        context: doc,
        text: '${'group'.tr()}: ${l.name}',
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.name, style: t.bodyBold),
          if (l.barcode.isNotEmpty)
            Text('${'barcode'.tr()}: ${l.barcode}', style: t.smallStyle),
          DocumentTable(
            context: doc,
            columns: _columns,
            rows: [
              ['quantities'.tr(), ...l.quantities],
              ['costs'.tr(), ...l.costs],
              ['totals'.tr(), ...l.totals],
            ],
          ),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }
}
