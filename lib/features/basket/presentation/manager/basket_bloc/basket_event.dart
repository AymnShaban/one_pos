part of '../../../basket_imports.dart';

abstract class BasketEvent extends Equatable {
  const BasketEvent();
  @override
  List<Object?> get props => [];
}

class FetchBasketItems extends BasketEvent {
  const FetchBasketItems();
  @override
  List<Object?> get props => [];
}

class DeleteBasketItem extends BasketEvent {
  final int productId;
  final String productBarcode;

  final num? unitValue;
  final bool matchUnit;
  const DeleteBasketItem(
    this.productId,
    this.productBarcode, {
    this.unitValue,
    this.matchUnit = false,
  });
  @override
  List<Object?> get props => [productId, productBarcode, unitValue, matchUnit];
}

class RemoveBasketLine extends BasketEvent {
  final ItemModel item;

  const RemoveBasketLine(this.item);

  @override
  List<Object?> get props => [item];
}

class ClearBasket extends BasketEvent {
  const ClearBasket();

  @override
  List<Object?> get props => [];
}

class EditBasketItem extends BasketEvent {
  final ItemModel item;

  const EditBasketItem(this.item);

  @override
  List<Object?> get props => [item];
}
