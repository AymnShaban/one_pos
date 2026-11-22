import 'package:get_it/get_it.dart';

import '../../../../feature/main/main_reports/shared/data/reports_data_source.dart';
import '../../../../feature/main/main_reports/shared/data/reports_lookup_data_source.dart';
import '../../../cache/lookup_cache.dart';
import '../../../datasource/generic_data_source.dart';

class SharedReportsServiceLocator {
  static Future<void> init({required GetIt getIt}) async {
    getIt.registerLazySingleton<LookupCache>(() => LookupCache.instance);
    getIt.registerLazySingleton<ReportsLookupDataSource>(
      () => ReportsLookupDataSource(
        genericDataSource: getIt<GenericDataSource>(),
        cache: getIt<LookupCache>(),
      ),
    );
    getIt.registerLazySingleton<MainReportsDataSource>(
      () =>
          MainReportsDataSource(genericDataSource: getIt<GenericDataSource>()),
    );
  }
}
