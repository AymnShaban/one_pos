import 'package:equatable/equatable.dart';
import '../../../data/models/report_account.dart';

class RevenueAccountModel extends Equatable implements ReportAccount {
  @override
  final int id;
  @override
  final String name;
  final String code;

  const RevenueAccountModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory RevenueAccountModel.fromJson(Map<String, dynamic> json) {
    return RevenueAccountModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'code': code};
  }

  @override
  List<Object?> get props => [id, name, code];
}
