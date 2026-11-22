part of '../../basket_imports.dart';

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

class UpdateQuantity extends BasketEvent {
  final int productId;
  final int newQuantity;
  final String barCode;

  const UpdateQuantity(this.productId, this.newQuantity, this.barCode);
  @override
  List<Object?> get props => [productId, newQuantity, barCode];
}

class DeleteBasketItem extends BasketEvent {
  final int productId;
  final String productBarcode;

  /// POS-019: when [matchUnit] is true only the line with [unitValue] is hit.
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

class ClearBasket extends BasketEvent {
  const ClearBasket();

  @override
  List<Object?> get props => [];
}

/// Inline edit of a single line (quantity / price / discount). Carries the
/// full updated [item]; the bloc persists it and swaps it into the list.
class EditBasketItem extends BasketEvent {
  final ItemModel item;

  const EditBasketItem(this.item);

  @override
  List<Object?> get props => [item];
}
