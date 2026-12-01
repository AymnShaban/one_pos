part of '../../live_sales_report_imports.dart';

class LiveSalesDocument extends StatelessWidget {
  const LiveSalesDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final LiveSalesDocumentData data;

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'live_sales_report.title'.tr(),
          subtitle:
              '${'document_printing.report_period'.tr()}: '
              '${DocumentDates.isolate(data.filters.period)}',
        ),
        DocumentFiltersBlock(context: doc, filters: data.filters.entries),
        DocumentInfoRow(
          context: doc,
          label: 'document_printing.records_count'.tr(),
          value: '${data.invoiceCount}',
          numeric: true,
          bold: true,
        ),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.sections.isEmpty) DocumentEmptyNote(context: doc),
        ...data.sections.map(
          (s) => _LiveSalesSectionBlock(doc: doc, section: s),
        ),
        DocumentSectionTitle(
          context: doc,
          text: 'document_printing.grand_totals'.tr(),
        ),
        ...data.totals.map(
          (e) => DocumentInfoRow(
            context: doc,
            label: e.label,
            value: e.value,
            numeric: true,
            bold: true,
          ),
        ),
        DocumentFooter(context: doc),
      ],
    );
  }
}

class _LiveSalesSectionBlock extends StatelessWidget {
  const _LiveSalesSectionBlock({required this.doc, required this.section});

  final DocumentContext doc;

  final LiveSalesDocumentSection section;

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (section.title.isNotEmpty)
          DocumentSectionTitle(context: doc, text: section.title),
        ...section.stats.map(
          (e) => DocumentInfoRow(
            context: doc,
            label: e.label,
            value: e.value,
            numeric: true,
          ),
        ),
        if (section.rows.isNotEmpty) ...[
          SizedBox(height: t.gap / 2),
          DocumentTable(
            context: doc,
            columns: [
              DocumentColumn('live_sales_report.invoice'.tr(), flex: 3),
              DocumentColumn('live_sales_report.qty'.tr(), numeric: true),
              DocumentColumn(
                'live_sales_report.value'.tr(),
                flex: 3,
                numeric: true,
              ),
            ],
            rows: section.rows,
          ),
        ],
        if (section.payments.isNotEmpty) ...[
          DocumentSectionTitle(
            context: doc,
            text: 'live_sales_report.payment_methods'.tr(),
          ),
          ...section.payments.map(
            (e) => DocumentInfoRow(
              context: doc,
              label: e.label,
              value: e.value,
              numeric: true,
            ),
          ),
        ],
        if (section.footer.isNotEmpty)
          Text(section.footer, style: t.smallStyle),
        SizedBox(height: t.gap),
        DocumentDivider(context: doc),
      ],
    );
  }
}
