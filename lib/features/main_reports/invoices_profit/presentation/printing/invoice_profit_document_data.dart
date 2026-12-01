import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart'
    show DocumentFilterEntry, DocumentReportFilters;
import '../../invoice_profit_imports.dart';

class InvoiceProfitLine {
  const InvoiceProfitLine({
    required this.number,
    required this.date,
    required this.type,
    required this.customer,
    required this.total,
    required this.cost,
    required this.profit,
    required this.netProfit,
    required this.isLoss,
    required this.isReturn,
    required this.details,
  });

  final String number;
  final String date;
  final String type;
  final String customer;
  final String total;
  final String cost;
  final String profit;
  final String netProfit;
  final bool isLoss;
  final bool isReturn;
  final List<DocumentFilterEntry> details;
}

class InvoiceProfitDocumentData {
  const InvoiceProfitDocumentData({
    required this.filters,
    required this.invoiceDates,
    required this.summary,
    required this.lines,
  });

  final DocumentReportFilters filters;
  final String invoiceDates;
  final List<DocumentFilterEntry> summary;
  final List<InvoiceProfitLine> lines;

  bool get isEmpty => lines.isEmpty;

  static String _f(double v) => formatNumber(v, decimals: 3);

  static String dateRange(List<InvoiceProfitItem> invoices) {
    if (invoices.isEmpty) return '';
    var first = invoices.first.dateDisplay;
    var last = first;
    for (final inv in invoices) {
      final d = inv.dateDisplay;
      if (d.compareTo(first) < 0) first = d;
      if (d.compareTo(last) > 0) last = d;
    }
    return '$first - $last';
  }

  static InvoiceProfitDocumentData from(
    InvoiceProfitResponseModel data, {
    required DocumentReportFilters filters,
    required bool isAr,
  }) {
    const e = DocumentReportFilters.entry;
    return InvoiceProfitDocumentData(
      filters: filters,
      invoiceDates: dateRange(data.rows),
      summary: [
        e('total', _f(data.totalSum)),
        e('cost', _f(data.costSum)),
        e('profits', _f(data.benifitSum)),
        e('net_profit', _f(data.finalSum)),
      ],
      lines: data.rows.map((r) => _line(r, isAr)).toList(),
    );
  }

  static InvoiceProfitLine _line(InvoiceProfitItem inv, bool isAr) {
    const e = DocumentReportFilters.entry;
    final customer = isAr || inv.acEName.trim().isEmpty
        ? inv.acName
        : inv.acEName;
    return InvoiceProfitLine(
      number: '${inv.blNo}',
      date: inv.dateDisplay,
      type: inv.billType,
      customer: customer,
      total: _f(inv.total),
      cost: _f(inv.cost),
      profit: _f(inv.benifit),
      netProfit: _f(inv.finalProfit),
      isLoss: inv.benifit < 0 || inv.finalProfit < 0,
      isReturn: inv.isReturn,
      details: [
        e('discount', _f(inv.disc)),
        e('extra', _f(inv.extra)),
        e('cost', _f(inv.cost)),
        e('net_value', _f(inv.netValue)),
        e('cost_profit_percentage', inv.costProfitsPercentage),
        if (inv.isReturn) e('return', 'yes'.tr()),
      ],
    );
  }
}
