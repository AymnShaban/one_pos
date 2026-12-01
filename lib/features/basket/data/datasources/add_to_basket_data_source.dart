part of '../../basket_imports.dart';

abstract interface class AddToBasketDataSource {
  Future<Either<Failure, void>> addToBasket(AddToBasketRequest request);
}

class AddToBasketDataSourceImpl implements AddToBasketDataSource {
  final IBasket _basketCache;

  AddToBasketDataSourceImpl(this._basketCache);

  @override
  Future<Either<Failure, void>> addToBasket(AddToBasketRequest request) async {
    try {
      if (request.item != null) {
        if (request.quantity != null) {
          await _basketCache.setBasketItemQuantity(
            request.item!,
            request.quantity!,
          );
        } else {
          await _basketCache.saveBasketItem(request.item!);
        }
        return const Right(null);
      } else {
        return Left(
          ParsingFailure(message: 'Product info missing for local storage'),
        );
      }
    } catch (e) {
      return Left(CacheFailure(message: DioFailureMapper.unexpectedMessage()));
    }
  }
}
