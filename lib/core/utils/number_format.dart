import 'package:intl/intl.dart';

final Map<int, NumberFormat> _groupedFormats = {};

String formatGrouped(num value, {int decimals = 3}) => _groupedFormats
    .putIfAbsent(
      decimals,
      () => NumberFormat(
        decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0',
        'en_US',
      ),
    )
    .format(value);

final RegExp _thousands = RegExp(r'\B(?=(\d{3})+(?!\d))');

String formatNumber(
  double value, {
  int decimals = 2,
  bool trailingMinus = false,
}) {
  final isNegative = value < 0;
  final absValue = value.abs().toStringAsFixed(decimals);
  final parts = absValue.split('.');
  final withCommas = parts[0].replaceAllMapped(_thousands, (m) => ',');
  final formatted = decimals > 0 ? '$withCommas.${parts[1]}' : withCommas;
  if (!isNegative) return formatted;
  return trailingMinus ? '$formatted-' : '-$formatted';
}

String formatPercent(double value, {int decimals = 3}) {
  return '${value.toStringAsFixed(decimals)}%';
}
