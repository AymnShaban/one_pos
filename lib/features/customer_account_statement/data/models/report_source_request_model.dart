import 'package:easy_localization/easy_localization.dart';

import '../../../../core/network/config/network_config.dart';
import 'customer_statement_request_data.dart';

export 'customer_account_statement_item_model.dart';
export 'customer_statement_request_data.dart';
export 'customer_statement_response_model.dart';

class ReportSourceModel {
  final int value;
  final String text;
  final bool checked;

  ReportSourceModel({
    required this.value,
    required this.text,
    required this.checked,
  });

  factory ReportSourceModel.fromJson(Map<String, dynamic> json) {
    return ReportSourceModel(
      value: json['Value'] as int? ?? 0,
      text: json['Text'] as String? ?? '',
      checked: json['Checked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'Value': value, 'Text': text, 'Checked': checked};
  }
}

class CustomerStatementRequestModel {
  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd', 'en_US');

  final CustomerStatementRequestData? request;
  final List<ReportSourceModel>? selectedReportSources;

  CustomerStatementRequestModel({this.request, this.selectedReportSources});

  factory CustomerStatementRequestModel.fromJson(Map<String, dynamic> json) {
    return CustomerStatementRequestModel(
      request: json['Request'] != null
          ? CustomerStatementRequestData.fromJson(json['Request'])
          : null,
      selectedReportSources: json['SelectedReportSources'] != null
          ? (json['SelectedReportSources'] as List)
                .map((e) => ReportSourceModel.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Request': request?.toJson(),
      'SelectedReportSources': selectedReportSources
          ?.map((e) => e.toJson())
          .toList(),
    };
  }

  factory CustomerStatementRequestModel.create({
    required String fromAccountId,
    required String toAccountId,
    required DateTime fromDate,
    required DateTime toDate,
    String? mainAccountId,
    String? currencyId,
    String? cultureName,
    List<ReportSourceModel>? reportSources,
  }) {
    return CustomerStatementRequestModel(
      request: CustomerStatementRequestData(
        selectedMainAccountDto: mainAccountId ?? '',
        selectedFromAccountDto: fromAccountId,
        selectedToAccountDto: toAccountId,
        selectedCurrencyDto: currencyId ?? '1',
        currencyRate: '1',
        fromDate: _apiDate.format(fromDate),
        toDate: _apiDate.format(toDate),
        selectedCostCenterDto: '',
        selectedCmbBranchDto: '',
        txtContain: '',
        txtNotContain: '',
        cultureName: cultureName ?? NetworkConfig.requestLanguage,
        chkShowPayBillChecked: true,
        chkGeneralChecked: false,
        chkLastConfirmityChecked: false,
        chkCBranchChecked: false,
        chkRefChecked: false,
        chkShowQtyChecked: false,
        chkZeroInvoicesChecked: false,
        chkOrderOperationsAccordingToInputChecked: true,
        chkDisplayBalanceAgesChecked: false,
        chkPreviousBalanceChecked: false,
        chkShowDeputyChecked: false,
        chkShowCheckChecked: false,
        chkShowNotes2Checked: false,
        chkPayConditionChecked: false,
        chkGroupByEntryChecked: false,
        chkShowNotesChecked: false,
        chkPhoneChecked: false,
        checkBox1Checked: false,
        chkFaxChecked: false,
        chkMailChecked: false,
        chkShowbudgetChecked: false,
        chkMultiDbChecked: false,
        chkAllSourcesChecked: false,
      ),
      selectedReportSources: reportSources,
    );
  }
}
