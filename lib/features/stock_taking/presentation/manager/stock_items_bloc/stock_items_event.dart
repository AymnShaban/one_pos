import 'package:equatable/equatable.dart';

sealed class StockItemsEvent extends Equatable {
  const StockItemsEvent();

  @override
  List<Object?> get props => [];
}

final class StockItemsRequested extends StockItemsEvent {
  const StockItemsRequested();
}

final class StockItemsNextPageRequested extends StockItemsEvent {
  final bool retry;

  const StockItemsNextPageRequested({this.retry = false});

  @override
  List<Object?> get props => [retry];
}
