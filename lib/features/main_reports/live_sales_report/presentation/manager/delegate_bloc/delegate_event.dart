part of '../../../live_sales_report_imports.dart';

abstract class DelegateEvent extends Equatable {
  const DelegateEvent();

  @override
  List<Object?> get props => [];
}

class LoadDelegates extends DelegateEvent {
  const LoadDelegates();
}
