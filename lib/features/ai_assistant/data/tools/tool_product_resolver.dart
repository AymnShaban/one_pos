import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

Future<({String id, String name})> resolveToolProduct(
  ReportsLookupDataSource lookup,
  String query,
  String languageCode,
) async {
  final list = ToolSupport.unwrap(await lookup.getProducts(search: query));
  final p = pickOne(
    list,
    query,
    parameter: 'product_name',
    names: (p) => [p.mtName, p.mteName],
    label: (p) => ToolSupport.name(p.mtName, p.mteName, languageCode),
    detail: (p) => ToolSupport.name(p.groupName, p.groupEName, languageCode),
    prefiltered: true,
  );
  return (
    id: p.mtid,
    name: ToolSupport.name(p.mtName, p.mteName, languageCode),
  );
}
