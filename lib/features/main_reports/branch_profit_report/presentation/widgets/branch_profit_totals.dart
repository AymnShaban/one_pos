import '../../data/models/branch_profit_response_model.dart';

class BranchProfitTotals {
  final double netProfit;
  final double sales;
  final double cost;
  final double expended;
  final bool isAnalysisOnly;

  const BranchProfitTotals({
    required this.netProfit,
    required this.sales,
    required this.cost,
    required this.expended,
    required this.isAnalysisOnly,
  });

  factory BranchProfitTotals.fromData(BranchProfitResponseModel data) {
    if (data.rows.isNotEmpty) {
      return BranchProfitTotals(
        netProfit: data.totalNetProfit,
        sales: data.totalSales,
        cost: data.totalCost,
        expended: data.totalExpended,
        isAnalysisOnly: false,
      );
    }
    double netProfit = 0;
    double sales = 0;
    double cost = 0;
    for (final row in data.analysisRows) {
      netProfit += row.credit - row.debit;
      sales += row.credit;
      cost += row.debit;
    }
    return BranchProfitTotals(
      netProfit: netProfit,
      sales: sales,
      cost: cost,
      expended: cost,
      isAnalysisOnly: data.analysisRows.isNotEmpty,
    );
  }
}
