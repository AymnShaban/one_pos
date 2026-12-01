part of '../../basket_imports.dart';

abstract interface class IBasket {
  Future<void> saveBasketItem(ItemModel item);

  Future<void> setBasketItemQuantity(ItemModel item, int quantity);

  Future<List<ItemModel>> getBasketItems();

  Future<void> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  });

  Future<void> updateBasketItem(ItemModel item);
  Future<void> clearBasket();
}
