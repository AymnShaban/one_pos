import '../../item_profit_import.dart';

class ItemProfitItemModel extends Equatable {
  final int blNo;
  final int matId;
  final String matName;
  final String matEName;
  final double qty;
  final String unit;
  final double price;
  final double total;
  final double discount;
  final double costPrice;
  final double totalCost;
  final double profit;
  final double totalProfit;
  final String notes;
  final String billArName;
  final int supposeType;
  final String serials;

  const ItemProfitItemModel({
    required this.blNo,
    required this.matId,
    required this.matName,
    required this.matEName,
    required this.qty,
    required this.unit,
    required this.price,
    required this.total,
    required this.discount,
    required this.costPrice,
    required this.totalCost,
    required this.profit,
    required this.totalProfit,
    required this.notes,
    required this.billArName,
    required this.supposeType,
    required this.serials,
  });

  factory ItemProfitItemModel.fromJson(Map<String, dynamic> json) {
    return ItemProfitItemModel(
      blNo: json['blNo'] ?? 0,
      matId: json['matId'] ?? 0,
      matName: json['matName'] ?? '',
      matEName: json['matEName'] ?? '',
      qty: (json['qty'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      costPrice: (json['costPrice'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
      totalProfit: (json['totalProfit'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      billArName: json['billArName'] ?? '',
      supposeType: json['supposeType'] ?? 0,
      serials: json['serials'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'blNo': blNo,
      'matId': matId,
      'matName': matName,
      'matEName': matEName,
      'qty': qty,
      'unit': unit,
      'price': price,
      'total': total,
      'discount': discount,
      'costPrice': costPrice,
      'totalCost': totalCost,
      'profit': profit,
      'totalProfit': totalProfit,
      'notes': notes,
      'billArName': billArName,
      'supposeType': supposeType,
      'serials': serials,
    };
  }

  @override
  List<Object?> get props => [
    blNo,
    matId,
    matName,
    matEName,
    qty,
    unit,
    price,
    total,
    discount,
    costPrice,
    totalCost,
    profit,
    totalProfit,
    notes,
    billArName,
    supposeType,
    serials,
  ];
}
