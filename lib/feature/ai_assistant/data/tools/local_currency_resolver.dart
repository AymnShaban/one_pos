import '../../../main/main_reports/shared/data/reports_lookup_data_source.dart';
import 'tool_support.dart';

/// Resolves the company's LOCAL currency for formatting tool amounts.
///
/// The app has no global currency setting; per ERP convention the local
/// currency is the one with exchange `rate == 1` in `/api/Currency/...`
/// (already cached 10 min by [ReportsLookupDataSource]). If it can't be
/// determined, amounts are formatted WITHOUT a currency — never a guessed
/// one. A lookup failure never fails the tool that needs it.
class LocalCurrencyResolver {
  LocalCurrencyResolver(this._lookup);

  final ReportsLookupDataSource? _lookup;
  ToolMoney? _cached;

  /// For tests: a fixed currency.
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
      if (money != null) _cached = money; // don't cache a failure
      return money ?? const ToolMoney('');
    } catch (_) {
      return const ToolMoney('');
    }
  }
}
