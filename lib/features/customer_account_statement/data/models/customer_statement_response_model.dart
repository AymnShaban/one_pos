import 'customer_account_statement_item_model.dart';

class CustomerStatementResponseModel {
  final String? acCode;
  final String? acName;
  final String? acEName;
  final String? aciCodeName;
  final String? txtPhone;
  final String? txtFax;
  final String? txtMail;
  final List<CustomerAccountStatementItemModel>?
  customerAccountsReportResultDtos;

  CustomerStatementResponseModel({
    this.acCode,
    this.acName,
    this.acEName,
    this.aciCodeName,
    this.txtPhone,
    this.txtFax,
    this.txtMail,
    this.customerAccountsReportResultDtos,
  });

  factory CustomerStatementResponseModel.fromJson(Map<String, dynamic> json) {
    return CustomerStatementResponseModel(
      acCode: json['acCode'] as String?,
      acName: json['acName'] as String?,
      acEName: json['acEName'] as String?,
      aciCodeName: json['aciCodeName'] as String?,
      txtPhone: json['txtPhone'] as String?,
      txtFax: json['txtFax'] as String?,
      txtMail: json['txtMail'] as String?,
      customerAccountsReportResultDtos:
          json['customerAccountsReportResultDtos'] != null
          ? (json['customerAccountsReportResultDtos'] as List)
                .map((e) => CustomerAccountStatementItemModel.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'acCode': acCode ?? '',
      'acName': acName ?? '',
      'acEName': acEName ?? '',
      'aciCodeName': aciCodeName ?? '',
      'txtPhone': txtPhone ?? '',
      'txtFax': txtFax ?? '',
      'txtMail': txtMail ?? '',
      'customerAccountsReportResultDtos': customerAccountsReportResultDtos
          ?.map((e) => e.toJson())
          .toList(),
    };
  }
}
