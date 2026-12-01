part of '../../basket_imports.dart';

abstract interface class PayWaysDataSource {
  Future<Either<Failure, List<PayWayModel>>> getPayWays();
}

class PayWaysDataSourceImpl implements PayWaysDataSource {
  final GenericDataSource _genericDataSource;
  final LookupCache _cache;

  static const String cacheKey = 'basket.pay_ways';

  PayWaysDataSourceImpl(this._genericDataSource, {LookupCache? cache})
    : _cache = cache ?? LookupCache.instance;

  @override
  Future<Either<Failure, List<PayWayModel>>> getPayWays() {
    return _cache.resolve<List<PayWayModel>>(
      cacheKey,
      () => _genericDataSource.fetchData<PayWayModel>(
        endpoint: EndPoints.getPayWays,
        fromJson: PayWayModel.fromJson,
      ),
    );
  }
}
