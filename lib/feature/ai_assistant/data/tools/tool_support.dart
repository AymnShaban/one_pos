import '../../../../core/http/either.dart';
import '../../../../core/http/failure.dart';
import '../../../../core/utils/money_format.dart';
import '../../domain/assistant_tool.dart';

/// Shared helpers for catalog tools.
class ToolSupport {
  const ToolSupport._();

  /// Unwraps a datasource result or throws the matching [ToolError].
  /// The server's message text is NOT forwarded (it may hold internals).
  static T unwrap<T>(Either<Failure, T> result) =>
      result.fold((f) => throw failureToToolError(f), (v) => v);

  static ToolError failureToToolError(Failure f) {
    if (f is ConnectionFailure || f is NetworkFailure) {
      return const ToolError(ToolErrorCode.network);
    }
    if (f is RequestTimeOutFailure || f is SendTimeOutFailure) {
      return const ToolError(ToolErrorCode.timeout);
    }
    if (f is UnauthorizedFailure || f is AuthFailure) {
      return const ToolError(ToolErrorCode.unauthorized);
    }
    return const ToolError(ToolErrorCode.server);
  }

  /// Picks the localized name, falling back to the other language.
  static String name(String? ar, String? en, String languageCode) {
    final a = (ar ?? '').trim();
    final e = (en ?? '').trim();
    if (languageCode == 'ar') return a.isNotEmpty ? a : e;
    return e.isNotEmpty ? e : a;
  }

  /// Masks a phone number to its last 3 digits ("•••• 567"); null if empty.
  static String? maskPhone(String? phone) {
    final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (digits.length <= 3) return '•••';
    return '•••• ${digits.substring(digits.length - 3)}';
  }

  /// yyyy-MM-dd.
  static String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// dd/MM/yyyy (the app's receipt date format).
  static String displayDate(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static const String datePattern = r'^\d{4}-\d{2}-\d{2}$';

  static DateTime parseYmd(String s) {
    final d = DateTime.tryParse(s);
    if (d == null) {
      throw ToolError(ToolErrorCode.invalidArguments, detail: 'bad date "$s"');
    }
    return DateTime(d.year, d.month, d.day);
  }
}

/// Formats money for the model with THE shared formatter (currency after
/// the amount). The model is instructed to quote `*_text` fields verbatim.
class ToolMoney {
  const ToolMoney(this.currency, {this.decimals = kReceiptMoneyDecimals});

  /// Local currency symbol, or '' when unknown (amount shown without one —
  /// never an invented currency).
  final String currency;
  final int decimals;

  String text(num amount) => formatMoney(amount, currency, decimals: decimals);
}
