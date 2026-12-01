part of '../../../sales_imports.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

class FilterByCategory extends SalesEvent {
  final int? categoryId;
  const FilterByCategory(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class LoadMoreProducts extends SalesEvent {
  const LoadMoreProducts();
}

class RetryProducts extends SalesEvent {
  const RetryProducts();
}

class ReloadProducts extends SalesEvent {
  const ReloadProducts();
}

class SetActivePattern extends SalesEvent {
  final int? patternId;
  const SetActivePattern(this.patternId);

  @override
  List<Object?> get props => [patternId];
}
