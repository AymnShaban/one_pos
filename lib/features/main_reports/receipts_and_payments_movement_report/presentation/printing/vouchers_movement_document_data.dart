import 'package:easy_localization/easy_localization.dart';

import '../../../../document_printing/document_printing_imports.dart'
    show DocumentDates, DocumentFilterEntry;
import '../../receipts_and_payments_movement_report_import.dart';
import 'vouchers_movement_filters.dart';

class VouchersMovementLine {
  const VouchersMovementLine({
    required this.type,
    required this.number,
    required this.date,
    required this.account,
    required this.amount,
    required this.signedAmount,
    required this.isReceipt,
    required this.posted,
    this.details = const [],
  });

  final String type;
  final String number;
  final String date;
  final String account;
  final String amount;
  final String signedAmount;
  final bool isReceipt;
  final String posted;
  final List<DocumentFilterEntry> details;
}

class VouchersMovementDocumentData {
  const VouchersMovementDocumentData({
    required this.period,
    required this.activity,
    required this.filters,
    required this.lines,
    required this.totalReceipt,
    required this.totalPayment,
    required this.net,
  });

  final String period;
  final String activity;
  final List<DocumentFilterEntry> filters;
  final List<VouchersMovementLine> lines;
  final String totalReceipt;
  final String totalPayment;
  final String net;

  bool get isEmpty => lines.isEmpty;

  int get count => lines.length;

  static VouchersMovementDocumentData from(
    EtMovementReportResponseModel report,
    VouchersMovementFilterSnapshot filters, {
    required bool isAr,
  }) {
    final net = report.totalReceipt - report.totalPayment;
    return VouchersMovementDocumentData(
      period: filters.period,
      activity: VouchersMovementFilterSnapshot.activityRange(report),
      filters: filters.entries,
      lines: report.data.map((item) => _line(item, isAr)).toList(),
      totalReceipt: formatNumber(report.totalReceipt, decimals: 3),
      totalPayment: formatNumber(report.totalPayment, decimals: 3),
      net: '${net >= 0 ? '+' : ''}${formatNumber(net, decimals: 3)}',
    );
  }

  static VouchersMovementLine _line(EtMovementItem item, bool isAr) {
    DocumentFilterEntry d(String key, String? value) =>
        DocumentFilterEntry(label: key.tr(), value: value ?? '');
    return VouchersMovementLine(
      type: item.typeName(isAr),
      number: item.etNumber.toString(),
      date: DocumentDates.day(item.etDate),
      account: item.acName,
      amount: formatNumber(item.balance, decimals: 3),
      signedAmount: item.signedAmountText,
      isReceipt: item.isReceipt,
      posted: (item.isPost ? 'yes' : 'no').tr(),
      details: DocumentFilterEntry.compact([
        d('check_number', item.chkNum),
        d(
          'due_date',
          item.chkDate == null ? null : DocumentDates.day(item.chkDate!),
        ),
        d('rep_name', item.empName),
        d('received_from', item.receivedFrom),
        d('delivered_to', item.deliveredTo),
        d('cost_center', item.coName),
        d('notes', item.notes),
      ]),
    );
  }
}
