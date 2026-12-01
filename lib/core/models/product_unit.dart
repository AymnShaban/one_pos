import 'package:equatable/equatable.dart';

class ProductUnit extends Equatable {
  final int unitId;
  final String unitArName;
  final String unitEnName;
  final num unitValue;
  final double sale;
  final double retail;
  final double billPrice;
  final double wholePrice;
  final double halfWholePrice;
  final String? barcode;

  const ProductUnit({
    required this.unitId,
    required this.unitArName,
    required this.unitEnName,
    required this.unitValue,
    required this.sale,
    required this.retail,
    required this.billPrice,
    required this.wholePrice,
    required this.halfWholePrice,
    this.barcode,
  });

  factory ProductUnit.fromJson(Map<String, dynamic> json, {String? barcode}) {
    double d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;
    return ProductUnit(
      unitId: (json['unitID'] as num?)?.toInt() ?? 0,
      unitArName: json['unitName'] as String? ?? '',
      unitEnName: json['unitEnName'] as String? ?? '',
      unitValue: (json['unitVal'] as num?) ?? 1,
      sale: d(json['sale']),
      retail: d(json['retail']),
      billPrice: d(json['billPrice']),
      wholePrice: d(json['whole']),
      halfWholePrice: d(json['halfWhole']),
      barcode: (barcode != null && barcode.isNotEmpty) ? barcode : null,
    );
  }

  double get effectivePrice => billPrice > 0 ? billPrice : sale;

  @override
  List<Object?> get props => [unitId, unitValue, billPrice, sale, retail];
}
