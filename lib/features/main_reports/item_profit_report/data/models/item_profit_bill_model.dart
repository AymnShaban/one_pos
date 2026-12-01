import '../../item_profit_import.dart';

class BillModel extends Equatable {
  final int billId;
  final int blNo;
  final String blDate;
  final String dateDisplay;
  final String billType;
  final int supposeType;
  final bool isReturn;
  final String customerName;
  final String customerCode;
  final String branchName;
  final String payWayType;
  final double totalQty;
  final int billNumber;
  final double disc;
  final double extra;
  final double billValue;
  final int branchId;
  final List<ItemProfitItemModel> items;

  const BillModel({
    required this.billId,
    required this.blNo,
    required this.blDate,
    required this.dateDisplay,
    required this.billType,
    required this.supposeType,
    required this.isReturn,
    required this.customerName,
    required this.customerCode,
    required this.branchName,
    required this.payWayType,
    required this.totalQty,
    required this.billNumber,
    required this.disc,
    required this.extra,
    required this.billValue,
    required this.branchId,
    required this.items,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      billId: json['billId'] ?? 0,
      blNo: json['blNo'] ?? 0,
      blDate: json['blDate'] ?? '',
      dateDisplay: json['dateDisplay'] ?? '',
      billType: json['billType'] ?? '',
      supposeType: json['supposeType'] ?? 0,
      isReturn: json['isReturn'] ?? false,
      customerName: json['customerName'] ?? '',
      customerCode: json['customerCode'] ?? '',
      branchName: json['branchName'] ?? '',
      payWayType: json['payWayType'] ?? '',
      totalQty: (json['totalQty'] ?? 0).toDouble(),
      billNumber: json['billNumber'] ?? 0,
      disc: (json['disc'] ?? 0).toDouble(),
      extra: (json['extra'] ?? 0).toDouble(),
      billValue: (json['billValue'] ?? 0).toDouble(),
      branchId: json['branchId'] ?? 0,
      items:
          (json['items'] as List?)
              ?.map((e) => ItemProfitItemModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'blNo': blNo,
      'blDate': blDate,
      'dateDisplay': dateDisplay,
      'billType': billType,
      'supposeType': supposeType,
      'isReturn': isReturn,
      'customerName': customerName,
      'customerCode': customerCode,
      'branchName': branchName,
      'payWayType': payWayType,
      'totalQty': totalQty,
      'billNumber': billNumber,
      'disc': disc,
      'extra': extra,
      'billValue': billValue,
      'branchId': branchId,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    billId,
    blNo,
    blDate,
    dateDisplay,
    billType,
    supposeType,
    isReturn,
    customerName,
    customerCode,
    branchName,
    payWayType,
    totalQty,
    billNumber,
    disc,
    extra,
    billValue,
    branchId,
    items,
  ];
}
