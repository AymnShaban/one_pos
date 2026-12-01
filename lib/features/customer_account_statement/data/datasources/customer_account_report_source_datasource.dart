import '../../../../core/cache/lookup_cache.dart';
import '../../customer_account_imports.dart';

abstract class CustomerAccountReportSourceDataSource {
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  getReportSources();
}

abstract interface class RefreshableReportSources {
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  refreshReportSources();
}

extension ReportSourcesLoad on CustomerAccountReportSourceDataSource {
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>> load({
    bool forceRefresh = false,
  }) {
    final self = this;
    if (forceRefresh && self is RefreshableReportSources) {
      return (self as RefreshableReportSources).refreshReportSources();
    }
    return getReportSources();
  }
}

class CustomerAccountReportSourceDataSourceImpl
    implements CustomerAccountReportSourceDataSource, RefreshableReportSources {
  final GenericDataSource genericDataSource;
  final LookupCache cache;

  CustomerAccountReportSourceDataSourceImpl({
    required this.genericDataSource,
    required this.cache,
  });

  @override
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  getReportSources() => _resolve(forceRefresh: false);

  @override
  Future<Either<Failure, List<CustomerAccountReportSourceModel>>>
  refreshReportSources() => _resolve(forceRefresh: true);

  Future<Either<Failure, List<CustomerAccountReportSourceModel>>> _resolve({
    required bool forceRefresh,
  }) async {
    final result = await cache.resolve<List<CustomerAccountReportSourceModel>>(
      'statement:${EndPoints.getCustomerAccountReportSources}?culture=${NetworkConfig.requestLanguage}',
      () => genericDataSource.fetchData<CustomerAccountReportSourceModel>(
        endpoint: EndPoints.getCustomerAccountReportSources,
        queryParameters: {'culture': NetworkConfig.requestLanguage},
        fromJson: CustomerAccountReportSourceModel.fromJson,
      ),
      forceRefresh: forceRefresh,
    );
    return result.fold((l) => Left(l), (r) => Right(List.of(r)));
  }
}
