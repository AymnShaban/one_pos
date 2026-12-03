part of '../../basket_imports.dart';

abstract interface class DeleteBasketDataSource {
  Future<Either<Failure, void>> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  });
  Future<Either<Failure, void>> removeBasketLine(ItemModel item);
  Future<Either<Failure, void>> clearBasket();
}

class DeleteBasketDataSourceImpl implements DeleteBasketDataSource {
  final IBasket _basketCache;

  DeleteBasketDataSourceImpl(this._basketCache);

  @override
  Future<Either<Failure, void>> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  }) async {
    try {
      await _basketCache.deleteBasketItem(
        productId,
        barCode,
        unitValue: unitValue,
        matchUnit: matchUnit,
      );
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: DioFailureMapper.unexpectedMessage()));
    }
  }

  @override
  Future<Either<Failure, void>> removeBasketLine(ItemModel item) async {
    try {
      await _basketCache.setBasketItemQuantity(item, 0);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: DioFailureMapper.unexpectedMessage()));
    }
  }

  @override
  Future<Either<Failure, void>> clearBasket() async {
    try {
      await _basketCache.clearBasket();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: DioFailureMapper.unexpectedMessage()));
    }
  }
}
