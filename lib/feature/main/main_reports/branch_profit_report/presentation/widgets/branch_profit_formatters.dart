import 'package:easy_localization/easy_localization.dart';

abstract final class BranchProfitFormatters {
  static final NumberFormat _currency = NumberFormat('#,##0.000', 'en_US');
  static final NumberFormat _whole = NumberFormat('#,##0', 'en_US');

  static String currency(double amount) => _currency.format(amount);

  static String whole(double amount) => _whole.format(amount);

  static String compact(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  static String percent(double value) => '${value.toStringAsFixed(1)}%';
}
