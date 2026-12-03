import '../../../../../core/utils/number_format.dart';

abstract final class BranchProfitFormatters {
  static String currency(double amount) => formatGrouped(amount);

  static String whole(double amount) => formatGrouped(amount, decimals: 0);

  static String compact(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  static String percent(double value) => '${value.toStringAsFixed(1)}%';
}
