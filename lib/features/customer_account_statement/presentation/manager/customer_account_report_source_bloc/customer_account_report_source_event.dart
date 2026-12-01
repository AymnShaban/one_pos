import '../../../customer_account_imports.dart';

abstract class CustomerAccountReportSourceEvent extends Equatable {
  const CustomerAccountReportSourceEvent();

  @override
  List<Object?> get props => [];
}

class LoadCustomerAccountReportSources
    extends CustomerAccountReportSourceEvent {
  const LoadCustomerAccountReportSources({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

class SelectCustomerAccountReportSource
    extends CustomerAccountReportSourceEvent {
  final int value;

  const SelectCustomerAccountReportSource({required this.value});

  @override
  List<Object?> get props => [value];
}

class ClearCustomerAccountReportSources
    extends CustomerAccountReportSourceEvent {}

class SetCustomerAccountReportSources extends CustomerAccountReportSourceEvent {
  final Set<int> values;

  const SetCustomerAccountReportSources({required this.values});

  @override
  List<Object?> get props => [values];
}
