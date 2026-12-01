import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart';
import '../../data/models/branch_profit_response_model.dart';
import '../widgets/branch_profit_formatters.dart';
import '../widgets/branch_profit_totals.dart';

class BranchProfitLine {
  const BranchProfitLine({
    required this.name,
    required this.period,
    required this.sales,
    required this.cost,
    required this.gross,
    required this.expenses,
    required this.net,
    required this.margin,
    required this.isLoss,
  });

  final String name;
  final String period;
  final String sales;
  final String cost;
  final String gross;
  final String expenses;
  final String net;
  final String margin;
  final bool isLoss;
}

class BranchAnalysisLine {
  const BranchAnalysisLine({
    required this.label,
    required this.period,
    required this.debit,
    required this.credit,
    required this.balance,
    required this.isHeader,
  });

  final String label;
  final String period;
  final String debit;
  final String credit;
  final String balance;
  final bool isHeader;
}

class BranchProfitDocumentData {
  const BranchProfitDocumentData({
    required this.filters,
    required this.summary,
    required this.lines,
    required this.analysis,
  });

  final DocumentReportFilters filters;
  final List<DocumentFilterEntry> summary;
  final List<BranchProfitLine> lines;
  final List<BranchAnalysisLine> analysis;

  bool get isEmpty => lines.isEmpty && analysis.isEmpty;

  int get count => lines.isNotEmpty ? lines.length : analysis.length;

  static String _c(double v) => BranchProfitFormatters.currency(v);

  static BranchProfitDocumentData from(
    BranchProfitResponseModel data, {
    required DocumentReportFilters filters,
    required bool isAr,
  }) {
    final totals = BranchProfitTotals.fromData(data);
    final a = totals.isAnalysisOnly;
    DocumentFilterEntry e(String key, String value) =>
        DocumentReportFilters.entry(key, value);
    return BranchProfitDocumentData(
      filters: filters,
      summary: [
        e(
          a ? 'branch_profit.total_balance' : 'branch_profit.total_net_profit',
          _c(totals.netProfit),
        ),
        e(
          a ? 'branch_profit.total_credit' : 'branch_profit.sales',
          BranchProfitFormatters.whole(totals.sales),
        ),
        e(
          a ? 'branch_profit.total_debit' : 'branch_profit.cost',
          BranchProfitFormatters.whole(totals.cost),
        ),
        e(
          'branch_profit.expenses',
          BranchProfitFormatters.whole(totals.expended),
        ),
      ],
      lines: data.rows.map((r) => _line(r, isAr)).toList(),
      analysis: data.rows.isNotEmpty
          ? const []
          : data.analysisRows.map(_analysis).toList(),
    );
  }

  static BranchProfitLine _line(RowModel r, bool isAr) {
    final ar = r.branchName;
    final en = r.branchEName;
    final name = isAr
        ? (ar ?? en)
        : ((en != null && en.trim().isNotEmpty) ? en : ar);
    final margin = r.totalSales > 0 ? r.netProfit / r.totalSales * 100 : 0.0;
    return BranchProfitLine(
      name: name ?? 'branch_profit.unknown_branch'.tr(),
      period: r.periodLabel ?? '',
      sales: _c(r.totalSales),
      cost: _c(r.cost),
      gross: _c(r.benifit),
      expenses: _c(r.expended),
      net: _c(r.netProfit),
      margin: BranchProfitFormatters.percent(margin),
      isLoss: r.netProfit < 0,
    );
  }

  static BranchAnalysisLine _analysis(AnalysisRow r) => BranchAnalysisLine(
    label: r.label ?? '',
    period: r.isHeader ? '' : (r.periodLabel ?? ''),
    debit: _c(r.debit),
    credit: _c(r.credit),
    balance: _c(r.credit - r.debit),
    isHeader: r.isHeader,
  );
}
