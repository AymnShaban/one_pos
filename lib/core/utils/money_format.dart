/// THE money formatter for receipts (preview and print).
///
/// Always "amount currency": the currency comes AFTER the number in every
/// language, e.g. `9.00 د.ك` / `9.00 KWD`. Digits are Western (as the app
/// already prints them in ar / en / fr) and there is no thousands grouping,
/// matching the receipt's previous number format exactly. Only presentation —
/// the value is never rounded beyond [decimals] for display.
///
/// Bidi: the returned string is in LOGICAL order. Render it in a
/// left-to-right run (a `Text` with `textDirection: TextDirection.ltr`, which
/// the receipt renderer does for every money value) so an Arabic RTL receipt
/// shows the amount on the left and the currency right after it, never
/// `د.ك 9.00`. When money must be embedded inside a longer RTL string, wrap it
/// with [ltrIsolate].
library;

/// Decimal places used on receipts when no other setting is supplied
/// (the receipt has always printed 2).
const int kReceiptMoneyDecimals = 2;

/// Formats [amount] with [decimals] places followed by [currency] (if any).
///
/// A value that rounds to zero never shows a minus sign (`-0.00`).
String formatMoney(
  num amount,
  String currency, {
  int decimals = kReceiptMoneyDecimals,
}) {
  final number = formatAmount(amount, decimals: decimals);
  final cur = currency.trim();
  return cur.isEmpty ? number : '$number $cur';
}

/// The bare amount (no currency), formatted exactly like [formatMoney].
String formatAmount(num amount, {int decimals = kReceiptMoneyDecimals}) {
  final d = decimals.clamp(0, 6);
  var text = amount.toDouble().toStringAsFixed(d);
  // -0.00 → 0.00
  if (text.startsWith('-') && double.parse(text) == 0) text = text.substring(1);
  return text;
}

/// Wraps [text] in a Unicode LEFT-TO-RIGHT ISOLATE (U+2066 … U+2069) so it
/// keeps "amount currency" order when embedded in right-to-left text.
String ltrIsolate(String text) => '\u2066$text\u2069';
