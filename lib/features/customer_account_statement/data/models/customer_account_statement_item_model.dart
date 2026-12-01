class CustomerAccountStatementItemModel {
  final String? balance;
  final String? credit;
  final String? debit;
  final String? notes;
  final String? date;
  final String? document;
  final dynamic returnValue;
  final dynamic customerBranch;
  final dynamic account;
  final dynamic billTotalQty;
  final dynamic deputy;
  final dynamic colCheckNo;
  final dynamic colNotes2;
  final dynamic colPayConditions;
  final dynamic colNotes;
  final dynamic id;
  final dynamic billName;
  final dynamic suppType;
  final dynamic debitStyleBackColor;
  final dynamic creditStyleBackColor;
  final dynamic defaultCellStyleBackColor;

  CustomerAccountStatementItemModel({
    this.balance,
    this.credit,
    this.debit,
    this.notes,
    this.date,
    this.document,
    this.returnValue,
    this.customerBranch,
    this.account,
    this.billTotalQty,
    this.deputy,
    this.colCheckNo,
    this.colNotes2,
    this.colPayConditions,
    this.colNotes,
    this.id,
    this.billName,
    this.suppType,
    this.debitStyleBackColor,
    this.creditStyleBackColor,
    this.defaultCellStyleBackColor,
  });

  factory CustomerAccountStatementItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerAccountStatementItemModel(
      balance: json['balance'] as String?,
      credit: json['credit'] as String?,
      debit: json['debit'] as String?,
      notes: json['notes'] as String?,
      date: json['date'] as String?,
      document: json['document'] as String?,
      returnValue: json['return'],
      customerBranch: json['customerBranch'],
      account: json['account'],
      billTotalQty: json['billTotalQty'],
      deputy: json['deputy'],
      colCheckNo: json['col_CheckNo'],
      colNotes2: json['col_Notes2'],
      colPayConditions: json['col_PayConditions'],
      colNotes: json['col_Notes'],
      id: json['id'],
      billName: json['billName'],
      suppType: json['suppType'],
      debitStyleBackColor: json['debitStyleBackColor'],
      creditStyleBackColor: json['creditStyleBackColor'],
      defaultCellStyleBackColor: json['defaultCellStyleBackColor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance ?? '',
      'credit': credit ?? '',
      'debit': debit ?? '',
      'notes': notes ?? '',
      'date': date ?? '',
      'document': document ?? '',
      'return': returnValue,
      'customerBranch': customerBranch,
      'account': account,
      'billTotalQty': billTotalQty,
      'deputy': deputy,
      'col_CheckNo': colCheckNo,
      'col_Notes2': colNotes2,
      'col_PayConditions': colPayConditions,
      'col_Notes': colNotes,
      'id': id,
      'billName': billName,
      'suppType': suppType,
      'debitStyleBackColor': debitStyleBackColor,
      'creditStyleBackColor': creditStyleBackColor,
      'defaultCellStyleBackColor': defaultCellStyleBackColor,
    };
  }
}
