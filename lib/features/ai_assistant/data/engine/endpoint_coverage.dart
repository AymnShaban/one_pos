library;

import 'endpoint_coverage_model.dart';
import 'pos_endpoint_coverage.dart';
import 'report_endpoint_coverage.dart';

export 'endpoint_coverage_model.dart';

const Map<String, EndpointCoverage> endpointCoverage = {
  ...posEndpointCoverage,
  ...reportEndpointCoverage,
};
