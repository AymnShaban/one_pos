import '../../item_profit_import.dart';
export 'item_profit_bill_model.dart';
export 'item_profit_item_model.dart';

class ItemProfitResponseModel extends Equatable {
  final String startDate;
  final String endDate;
  final List<BranchGroupModel> branchGroups;
  final double totalQty;
  final double totalValue;
  final double totalCost;
  final double totalProfit;

  const ItemProfitResponseModel({
    required this.startDate,
    required this.endDate,
    required this.branchGroups,
    required this.totalQty,
    required this.totalValue,
    required this.totalCost,
    required this.totalProfit,
  });

  factory ItemProfitResponseModel.fromJson(Map<String, dynamic> json) {
    return ItemProfitResponseModel(
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      branchGroups:
          (json['branchGroups'] as List?)
              ?.map((e) => BranchGroupModel.fromJson(e))
              .toList() ??
          [],
      totalQty: (json['totalQty'] ?? 0).toDouble(),
      totalValue: (json['totalValue'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      totalProfit: (json['totalProfit'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate,
      'endDate': endDate,
      'branchGroups': branchGroups.map((e) => e.toJson()).toList(),
      'totalQty': totalQty,
      'totalValue': totalValue,
      'totalCost': totalCost,
      'totalProfit': totalProfit,
    };
  }

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    branchGroups,
    totalQty,
    totalValue,
    totalCost,
    totalProfit,
  ];
}

class BranchGroupModel extends Equatable {
  final int branchId;
  final String branchName;
  final List<BillModel> bills;
  final double totalQty;
  final double totalValue;
  final double totalCost;
  final double totalProfit;

  const BranchGroupModel({
    required this.branchId,
    required this.branchName,
    required this.bills,
    required this.totalQty,
    required this.totalValue,
    required this.totalCost,
    required this.totalProfit,
  });

  factory BranchGroupModel.fromJson(Map<String, dynamic> json) {
    return BranchGroupModel(
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      bills:
          (json['bills'] as List?)
              ?.map((e) => BillModel.fromJson(e))
              .toList() ??
          [],
      totalQty: (json['totalQty'] ?? 0).toDouble(),
      totalValue: (json['totalValue'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      totalProfit: (json['totalProfit'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'branchId': branchId,
      'branchName': branchName,
      'bills': bills.map((e) => e.toJson()).toList(),
      'totalQty': totalQty,
      'totalValue': totalValue,
      'totalCost': totalCost,
      'totalProfit': totalProfit,
    };
  }

  @override
  List<Object?> get props => [
    branchId,
    branchName,
    bills,
    totalQty,
    totalValue,
    totalCost,
    totalProfit,
  ];
}
