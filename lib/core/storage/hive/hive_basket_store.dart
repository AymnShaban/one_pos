part of 'hive_service_impl.dart';

mixin _HiveBasketStore implements IBasket {
  static bool _sameLine(ItemModel a, ItemModel b) =>
      a.productId == b.productId &&
      a.barCode == b.barCode &&
      (a.unitValue ?? 1) == (b.unitValue ?? 1);

  int? _indexOfLine(ItemModel item) => _HiveBoxes.basket?.values
      .toList()
      .indexWhere((element) => _sameLine(element, item));

  @override
  Future<void> saveBasketItem(ItemModel item) async {
    final box = _HiveBoxes.basket;
    final existingIndex = _indexOfLine(item);

    if (existingIndex != null && existingIndex != -1) {
      final existingItem = box?.getAt(existingIndex);
      if (existingItem != null) {
        await box?.putAt(
          existingIndex,
          existingItem.copyWith(salesQuantity: existingItem.salesQuantity + 1),
        );
      }
    } else {
      await box?.add(item.copyWith(salesQuantity: 1));
    }
  }

  @override
  Future<void> setBasketItemQuantity(ItemModel item, int quantity) async {
    final box = _HiveBoxes.basket;
    final existingIndex = _indexOfLine(item);

    if (quantity <= 0) {
      if (existingIndex != null && existingIndex != -1) {
        await box?.deleteAt(existingIndex);
      }
      return;
    }

    final existing = (existingIndex != null && existingIndex != -1)
        ? box?.getAt(existingIndex)
        : null;
    if (existing != null) {
      await box?.putAt(
        existingIndex!,
        existing.copyWith(salesQuantity: quantity),
      );
    } else {
      await box?.add(item.copyWith(salesQuantity: quantity));
    }
  }

  @override
  Future<List<ItemModel>> getBasketItems() async {
    return _HiveBoxes.basket?.values.toList() ?? [];
  }

  @override
  Future<void> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  }) async {
    final box = _HiveBoxes.basket;
    final existingIndex = box?.values.toList().indexWhere(
      (element) =>
          element.productId == productId &&
          element.barCode == barCode &&
          (!matchUnit || (element.unitValue ?? 1) == (unitValue ?? 1)),
    );

    if (existingIndex != null && existingIndex != -1) {
      final item = box?.getAt(existingIndex);
      if (item != null) {
        if (item.salesQuantity > 1) {
          await box?.putAt(
            existingIndex,
            item.copyWith(salesQuantity: item.salesQuantity - 1),
          );
        } else {
          await box?.deleteAt(existingIndex);
        }
      }
    }
  }

  @override
  Future<void> updateBasketItem(ItemModel item) async {
    final existingIndex = _indexOfLine(item);

    if (existingIndex != null && existingIndex != -1) {
      await _HiveBoxes.basket?.putAt(existingIndex, item);
    }
  }

  @override
  Future<void> clearBasket() async {
    await _HiveBoxes.basket?.clear();
  }
}
