class Client {
  final int id;
  final String name;
  final String code;

  Client({
    required this.id,
    required this.name,
    required this.code,
  });
}

class ClientStatementData {
  final double openingBalance;
  final double totalDebit;
  final double totalCredit;
  final double netBalance;
  final double closingBalance;
  final List<ClientTransaction> transactions;

  ClientStatementData({
    required this.openingBalance,
    required this.totalDebit,
    required this.totalCredit,
    required this.netBalance,
    required this.closingBalance,
    required this.transactions,
  });
}

class ClientTransaction {
  final String documentNo;
  final DateTime date;
  final double debit;
  final double credit;
  final double balance;
  final String? description;

  ClientTransaction({
    required this.documentNo,
    required this.date,
    required this.debit,
    required this.credit,
    required this.balance,
    this.description,
  });
}
