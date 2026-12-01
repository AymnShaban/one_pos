library;

const int kReceiptMoneyDecimals = 2;

String formatMoney(
  num amount,
  String currency, {
  int decimals = kReceiptMoneyDecimals,
}) {
  final number = formatAmount(amount, decimals: decimals);
  final cur = currency.trim();
  return cur.isEmpty ? number : '$number $cur';
}

String formatAmount(num amount, {int decimals = kReceiptMoneyDecimals}) {
  final d = decimals.clamp(0, 6);
  var text = amount.toDouble().toStringAsFixed(d);
  if (text.startsWith('-') && double.parse(text) == 0) text = text.substring(1);
  return text;
}

String ltrIsolate(String text) => '\u2066$text\u2069';
