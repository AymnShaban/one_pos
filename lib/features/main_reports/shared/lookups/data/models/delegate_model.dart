import 'package:equatable/equatable.dart';

class DelegateModel extends Equatable {
  final int empId;
  final String empName;

  const DelegateModel({required this.empId, required this.empName});

  factory DelegateModel.fromJson(Map<String, dynamic> json) {
    return DelegateModel(
      empId: int.tryParse(json['empId'].toString()) ?? 0,
      empName: json['empName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [empId];
}
