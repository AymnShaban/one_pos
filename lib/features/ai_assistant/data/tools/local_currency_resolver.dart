import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import 'tool_support.dart';

class LocalCurrencyResolver {
  LocalCurrencyResolver(this._lookup);

  final ReportsLookupDataSource? _lookup;
  ToolMoney? _cached;

  LocalCurrencyResolver.fixed(String currency)
    : _lookup = null,
      _cached = ToolMoney(currency);

  Future<ToolMoney> resolve() async {
    final cached = _cached;
    if (cached != null) return cached;
    final lookup = _lookup;
    if (lookup == null) return const ToolMoney('');
    try {
      final result = await lookup.getCurrencies();
      final money = result.fold((_) => null, (list) {
        for (final c in list) {
          if (c.rate == 1 && c.currencySymbol.trim().isNotEmpty) {
            return ToolMoney(c.currencySymbol.trim());
          }
        }
        return const ToolMoney('');
      });
      if (money != null) _cached = money;
      return money ?? const ToolMoney('');
    } catch (_) {
      return const ToolMoney('');
    }
  }
}
