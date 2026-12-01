import '../../invoice_profit_imports.dart';
export 'invoice_profit_item.dart';

class InvoiceProfitResponseModel extends Equatable {
  final double totalSum;
  final double costSum;
  final double benifitSum;
  final double finalSum;
  final double freeCostSum;
  final double discSum;
  final double extraSum;
  final double netValueSum;
  final double prepaidSum;
  final double remainderSum;
  final double weightSum;
  final String totalCostRatio;
  final String totalBenifitRatio;
  final String totalDiscRatio;
  final String totalExtraRatio;
  final String totalFinalRatio;
  final String startDate;
  final String endDate;
  final String mode;
  final List<InvoiceProfitItem> rows;

  const InvoiceProfitResponseModel({
    required this.totalSum,
    required this.costSum,
    required this.benifitSum,
    required this.finalSum,
    required this.freeCostSum,
    required this.discSum,
    required this.extraSum,
    required this.netValueSum,
    required this.prepaidSum,
    required this.remainderSum,
    required this.weightSum,
    required this.totalCostRatio,
    required this.totalBenifitRatio,
    required this.totalDiscRatio,
    required this.totalExtraRatio,
    required this.totalFinalRatio,
    required this.startDate,
    required this.endDate,
    required this.mode,
    required this.rows,
  });

  factory InvoiceProfitResponseModel.fromJson(Map<String, dynamic> json) {
    final rowsList = json['rows'] as List? ?? [];
    return InvoiceProfitResponseModel(
      totalSum: (json['totalSum'] ?? 0).toDouble(),
      costSum: (json['costSum'] ?? 0).toDouble(),
      benifitSum: (json['benifitSum'] ?? 0).toDouble(),
      finalSum: (json['finalSum'] ?? 0).toDouble(),
      freeCostSum: (json['freeCostSum'] ?? 0).toDouble(),
      discSum: (json['discSum'] ?? 0).toDouble(),
      extraSum: (json['extraSum'] ?? 0).toDouble(),
      netValueSum: (json['netValueSum'] ?? 0).toDouble(),
      prepaidSum: (json['prepaidSum'] ?? 0).toDouble(),
      remainderSum: (json['remainderSum'] ?? 0).toDouble(),
      weightSum: (json['weightSum'] ?? 0).toDouble(),
      totalCostRatio: json['totalCostRatio'] ?? '0',
      totalBenifitRatio: json['totalBenifitRatio'] ?? '0',
      totalDiscRatio: json['totalDiscRatio'] ?? '0',
      totalExtraRatio: json['totalExtraRatio'] ?? '0',
      totalFinalRatio: json['totalFinalRatio'] ?? '0',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      mode: json['mode'] ?? '',
      rows: rowsList.map((item) => InvoiceProfitItem.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSum': totalSum,
      'costSum': costSum,
      'benifitSum': benifitSum,
      'finalSum': finalSum,
      'freeCostSum': freeCostSum,
      'discSum': discSum,
      'extraSum': extraSum,
      'netValueSum': netValueSum,
      'prepaidSum': prepaidSum,
      'remainderSum': remainderSum,
      'weightSum': weightSum,
      'totalCostRatio': totalCostRatio,
      'totalBenifitRatio': totalBenifitRatio,
      'totalDiscRatio': totalDiscRatio,
      'totalExtraRatio': totalExtraRatio,
      'totalFinalRatio': totalFinalRatio,
      'startDate': startDate,
      'endDate': endDate,
      'mode': mode,
      'rows': rows.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    totalSum,
    costSum,
    benifitSum,
    finalSum,
    freeCostSum,
    discSum,
    extraSum,
    netValueSum,
    prepaidSum,
    remainderSum,
    weightSum,
    totalCostRatio,
    totalBenifitRatio,
    totalDiscRatio,
    totalExtraRatio,
    totalFinalRatio,
    startDate,
    endDate,
    mode,
    rows,
  ];
}
