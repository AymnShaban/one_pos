import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../data/models/customer_account_response_model.dart';

class StatementFormatters {
  const StatementFormatters._();

  static final NumberFormat _currency = NumberFormat('#,##0.000', 'en_US');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final List<DateFormat> _parsers = [
    'dd / MM / yyyy',
    'dd/MM/yyyy',
    'yyyy-MM-dd',
    'MM/dd/yyyy',
    'yyyy-MM-ddTHH:mm:ss',
    'yyyy-MM-ddTHH:mm:ss.SSS',
  ].map(DateFormat.new).toList(growable: false);

  static String currency(double amount) => _currency.format(amount);

  static String date(DateTime date) => _date.format(date);

  static double amount(String? value) => double.tryParse(value ?? '0') ?? 0.0;

  static DateTime? parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    final trimmed = value.trim();
    for (final parser in _parsers) {
      try {
        return parser.parse(trimmed);
      } catch (_) {}
    }
    return null;
  }
}

class StatementTotals {
  const StatementTotals({
    required this.count,
    required this.totalDebit,
    required this.totalCredit,
    required this.openingBalance,
    required this.closingBalance,
  });

  factory StatementTotals.fromItems(
    List<CustomerAccountStatementItemModel> items,
  ) {
    var debit = 0.0;
    var credit = 0.0;
    for (final item in items) {
      debit += StatementFormatters.amount(item.debit);
      credit += StatementFormatters.amount(item.credit);
    }
    return StatementTotals(
      count: items.length,
      totalDebit: debit,
      totalCredit: credit,
      openingBalance: items.isEmpty
          ? 0.0
          : StatementFormatters.amount(items.first.balance),
      closingBalance: items.isEmpty
          ? 0.0
          : StatementFormatters.amount(items.last.balance),
    );
  }

  final int count;
  final double totalDebit;
  final double totalCredit;
  final double openingBalance;
  final double closingBalance;

  double get netMovement => totalCredit - totalDebit;
}

Color statementSignColor(double value) =>
    value >= 0 ? AppColors.green : AppColors.red;

class StatementEntry {
  const StatementEntry({
    required this.debit,
    required this.credit,
    required this.balance,
    required this.dateText,
  });

  factory StatementEntry.fromItem(CustomerAccountStatementItemModel item) {
    final date = StatementFormatters.parseDate(item.date);
    return StatementEntry(
      debit: StatementFormatters.amount(item.debit),
      credit: StatementFormatters.amount(item.credit),
      balance: StatementFormatters.amount(item.balance),
      dateText: date != null ? StatementFormatters.date(date) : null,
    );
  }

  final double debit;
  final double credit;
  final double balance;
  final String? dateText;

  bool get isDebit => debit > 0;
  bool get isCredit => credit > 0;
}
