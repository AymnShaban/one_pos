import '../../../receipts_and_payments_movement_report_import.dart';

abstract class DeliveredToEvent extends Equatable {
  const DeliveredToEvent();

  @override
  List<Object?> get props => [];
}

class LoadDeliveredTo extends DeliveredToEvent {
  final String? search;
  final bool forceRefresh;

  const LoadDeliveredTo({this.search, this.forceRefresh = false});

  @override
  List<Object?> get props => [search, forceRefresh];
}

class SelectDeliveredTo extends DeliveredToEvent {
  final String name;

  const SelectDeliveredTo({required this.name});

  @override
  List<Object?> get props => [name];
}
