import '../../../../invoice_profit_imports.dart';

abstract class BillSourcesEvent extends Equatable {
  const BillSourcesEvent();

  @override
  List<Object?> get props => [];
}

class LoadBillSources extends BillSourcesEvent {
  const LoadBillSources({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

class SelectBillSource extends BillSourcesEvent {
  final int billSourceId;

  const SelectBillSource({required this.billSourceId});

  @override
  List<Object?> get props => [billSourceId];
}
