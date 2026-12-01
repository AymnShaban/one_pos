import 'package:equatable/equatable.dart';

import '../../../data/models/add_stock_items_request.dart';

sealed class StockEvent extends Equatable {
  const StockEvent();

  @override
  List<Object?> get props => [];
}

final class StockStoresRequested extends StockEvent {
  const StockStoresRequested();
}

final class StockItemsSubmitted extends StockEvent {
  final AddStockItemsRequest request;

  const StockItemsSubmitted(this.request);

  @override
  List<Object?> get props => [request];
}

final class StockAddStateReset extends StockEvent {
  const StockAddStateReset();
}
