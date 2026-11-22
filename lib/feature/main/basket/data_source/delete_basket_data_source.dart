part of '../basket_imports.dart';

abstract interface class DeleteBasketDataSource {
  Future<Either<Failure, void>> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  });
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
      return Left(
        CacheFailure(
          message: 'Failed to delete from local basket: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> clearBasket() async {
    try {
      await _basketCache.clearBasket();
      return const Right(null);
    } catch (e) {
      return Left(
        CacheFailure(message: 'Failed to clear local basket: ${e.toString()}'),
      );
    }
  }
}
