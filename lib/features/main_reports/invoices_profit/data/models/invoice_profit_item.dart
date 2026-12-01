import '../../invoice_profit_imports.dart';

class InvoiceProfitItem extends Equatable {
  final int blNo;
  final String blDate;
  final String dateDisplay;
  final String billType;
  final String billName;
  final int supposeType;
  final int id;
  final String acName;
  final String acEName;
  final String acCode;
  final int custId;
  final double total;
  final double cost;
  final double freeCost;
  final double benifit;
  final double disc;
  final double extra;
  final double netValue;
  final double finalProfit;
  final String costPercentage;
  final String netProfitsPercentage;
  final String costProfitsPercentage;
  final double prepaid;
  final double remainder;
  final double totalWeight;
  final String brName;
  final String freeTypeName;
  final String remainderColor;
  final bool isReturn;
  final bool isSalesmanHeader;
  final String salesmanName;
  final int empId;
  final double salesmanTotal;
  final double salesmanCost;
  final double salesmanBenifit;
  final double salesmanFinal;

  const InvoiceProfitItem({
    required this.blNo,
    required this.blDate,
    required this.dateDisplay,
    required this.billType,
    required this.billName,
    required this.supposeType,
    required this.id,
    required this.acName,
    required this.acEName,
    required this.acCode,
    required this.custId,
    required this.total,
    required this.cost,
    required this.freeCost,
    required this.benifit,
    required this.disc,
    required this.extra,
    required this.netValue,
    required this.finalProfit,
    required this.costPercentage,
    required this.netProfitsPercentage,
    required this.costProfitsPercentage,
    required this.prepaid,
    required this.remainder,
    required this.totalWeight,
    required this.brName,
    required this.freeTypeName,
    required this.remainderColor,
    required this.isReturn,
    required this.isSalesmanHeader,
    required this.salesmanName,
    required this.empId,
    required this.salesmanTotal,
    required this.salesmanCost,
    required this.salesmanBenifit,
    required this.salesmanFinal,
  });

  factory InvoiceProfitItem.fromJson(Map<String, dynamic> json) {
    return InvoiceProfitItem(
      blNo: json['blNo'] ?? 0,
      blDate: json['blDate'] ?? '',
      dateDisplay: json['dateDisplay'] ?? '',
      billType: json['billType'] ?? '',
      billName: json['billName'] ?? '',
      supposeType: json['supposeType'] ?? 0,
      id: json['id'] ?? 0,
      acName: json['acName'] ?? '',
      acEName: json['acEName'] ?? '',
      acCode: json['acCode'] ?? '',
      custId: json['custId'] ?? 0,
      total: (json['total'] ?? 0).toDouble(),
      cost: (json['cost'] ?? 0).toDouble(),
      freeCost: (json['freeCost'] ?? 0).toDouble(),
      benifit: (json['benifit'] ?? 0).toDouble(),
      disc: (json['disc'] ?? 0).toDouble(),
      extra: (json['extra'] ?? 0).toDouble(),
      netValue: (json['netValue'] ?? 0).toDouble(),
      finalProfit: (json['final'] ?? 0).toDouble(),
      costPercentage: json['costPercentage'] ?? '0%',
      netProfitsPercentage: json['netProfitsPercentage'] ?? '0%',
      costProfitsPercentage: json['costProfitsPercentage'] ?? '0%',
      prepaid: (json['prepaid'] ?? 0).toDouble(),
      remainder: (json['remainder'] ?? 0).toDouble(),
      totalWeight: (json['totalWeight'] ?? 0).toDouble(),
      brName: json['brName'] ?? '',
      freeTypeName: json['freeTypeName'] ?? '',
      remainderColor: json['remainderColor'] ?? '',
      isReturn: json['isReturn'] ?? false,
      isSalesmanHeader: json['isSalesmanHeader'] ?? false,
      salesmanName: json['salesmanName'] ?? '',
      empId: json['empId'] ?? 0,
      salesmanTotal: (json['salesmanTotal'] ?? 0).toDouble(),
      salesmanCost: (json['salesmanCost'] ?? 0).toDouble(),
      salesmanBenifit: (json['salesmanBenifit'] ?? 0).toDouble(),
      salesmanFinal: (json['salesmanFinal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'blNo': blNo,
      'blDate': blDate,
      'dateDisplay': dateDisplay,
      'billType': billType,
      'billName': billName,
      'supposeType': supposeType,
      'id': id,
      'acName': acName,
      'acEName': acEName,
      'acCode': acCode,
      'custId': custId,
      'total': total,
      'cost': cost,
      'freeCost': freeCost,
      'benifit': benifit,
      'disc': disc,
      'extra': extra,
      'netValue': netValue,
      'final': finalProfit,
      'costPercentage': costPercentage,
      'netProfitsPercentage': netProfitsPercentage,
      'costProfitsPercentage': costProfitsPercentage,
      'prepaid': prepaid,
      'remainder': remainder,
      'totalWeight': totalWeight,
      'brName': brName,
      'freeTypeName': freeTypeName,
      'remainderColor': remainderColor,
      'isReturn': isReturn,
      'isSalesmanHeader': isSalesmanHeader,
      'salesmanName': salesmanName,
      'empId': empId,
      'salesmanTotal': salesmanTotal,
      'salesmanCost': salesmanCost,
      'salesmanBenifit': salesmanBenifit,
      'salesmanFinal': salesmanFinal,
    };
  }

  @override
  List<Object?> get props => [
    blNo,
    blDate,
    dateDisplay,
    billType,
    billName,
    supposeType,
    id,
    acName,
    acEName,
    acCode,
    custId,
    total,
    cost,
    freeCost,
    benifit,
    disc,
    extra,
    netValue,
    finalProfit,
    costPercentage,
    netProfitsPercentage,
    costProfitsPercentage,
    prepaid,
    remainder,
    totalWeight,
    brName,
    freeTypeName,
    remainderColor,
    isReturn,
    isSalesmanHeader,
    salesmanName,
    empId,
    salesmanTotal,
    salesmanCost,
    salesmanBenifit,
    salesmanFinal,
  ];
}
