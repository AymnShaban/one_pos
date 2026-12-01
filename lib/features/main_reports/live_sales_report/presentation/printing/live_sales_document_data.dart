part of '../../live_sales_report_imports.dart';

class LiveSalesDocumentSection {
  const LiveSalesDocumentSection({
    required this.title,
    required this.stats,
    required this.rows,
    required this.payments,
    required this.footer,
  });

  final String title;
  final List<DocumentFilterEntry> stats;
  final List<List<String>> rows;
  final List<DocumentFilterEntry> payments;
  final String footer;
}

class LiveSalesDocumentData {
  const LiveSalesDocumentData({
    required this.filters,
    required this.sections,
    required this.totals,
  });

  final DocumentReportFilters filters;
  final List<LiveSalesDocumentSection> sections;
  final List<DocumentFilterEntry> totals;

  bool get isEmpty => sections.every((s) => s.rows.isEmpty);

  int get invoiceCount => sections.fold(0, (n, s) => n + s.rows.length);

  static LiveSalesDocumentData from(
    List<SalesMovementsReportPage> items, {
    required DocumentReportFilters filters,
    List<String> sellerHeaders = const [],
  }) {
    final branchPages = items
        .where((p) => p.cardHeaderText.isNotEmpty || p.rows.isNotEmpty)
        .toList();
    final pagesForTotals = branchPages.isNotEmpty ? branchPages : items;
    final totals = _SummaryCards(
      totals: _SalesTotals.fromPages(pagesForTotals),
    )._buildCards();
    return LiveSalesDocumentData(
      filters: filters,
      sections: List.generate(
        branchPages.length,
        (i) => _section(
          branchPages[i],
          i < sellerHeaders.length ? sellerHeaders[i] : null,
        ),
      ),
      totals: totals
          .map((c) => DocumentFilterEntry(label: c.label, value: c.value))
          .toList(),
    );
  }

  static LiveSalesDocumentSection _section(
    SalesMovementsReportPage page,
    String? headerOverride,
  ) {
    final card = _ReportPageCard(page: page, headerOverride: headerOverride);
    final hasPayments = page.paymentMethods.trim().isNotEmpty;
    return LiveSalesDocumentSection(
      title: (headerOverride != null && headerOverride.isNotEmpty)
          ? headerOverride
          : page.cardHeaderText,
      stats: card
          ._stats()
          .map((s) => DocumentFilterEntry(label: s.$1, value: s.$2))
          .toList(),
      rows: page.rows.map((r) => [r.blNo, r.qty, r.finalValue]).toList(),
      payments: hasPayments
          ? _PaymentMethodChips(raw: page.paymentMethods)
                ._parse()
                .map((m) => DocumentFilterEntry(label: m.$1, value: m.$2))
                .toList()
          : const [],
      footer: page.cardFooterText.isNotEmpty && !hasPayments
          ? page.cardFooterText
          : '',
    );
  }
}
