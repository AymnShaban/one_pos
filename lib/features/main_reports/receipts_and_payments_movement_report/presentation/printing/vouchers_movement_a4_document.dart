import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import 'vouchers_movement_document_data.dart';

class VouchersMovementA4Document extends StatelessWidget {
  const VouchersMovementA4Document({
    super.key,
    required this.doc,
    required this.data,
  });

  final DocumentContext doc;

  final VouchersMovementDocumentData data;

  static List<DocumentColumn> get _columns => [
    DocumentColumn('date'.tr(), flex: 3),
    DocumentColumn('voucher_type'.tr(), flex: 4),
    DocumentColumn('voucher_number'.tr(), flex: 2, numeric: true),
    DocumentColumn('account'.tr(), flex: 6),
    DocumentColumn('receipt'.tr(), flex: 3, numeric: true),
    DocumentColumn('payment'.tr(), flex: 3, numeric: true),
    DocumentColumn('posted'.tr(), flex: 2),
  ];

  List<String> _cells(VouchersMovementLine l) => [
    l.date,
    l.type,
    l.number,
    l.details.isEmpty
        ? l.account
        : '${l.account}\n${l.details.map((d) => '${d.label}: ${d.value}').join('\n')}',
    l.isReceipt ? l.amount : '',
    l.isReceipt ? '' : l.amount,
    l.posted,
  ];

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(
          context: doc,
          title: 'receipts_and_payments_movement'.tr(),
          subtitle:
              '${'document_printing.report_period'.tr()}: '
              '${DocumentDates.isolate(data.period)}',
        ),
        if (data.activity.isNotEmpty)
          DocumentInfoRow(
            context: doc,
            label: 'document_printing.voucher_dates'.tr(),
            value: data.activity,
            numeric: true,
            small: true,
          ),
        DocumentFiltersBlock(context: doc, filters: data.filters),
        DocumentInfoRow(
          context: doc,
          label: 'document_printing.records_count'.tr(),
          value: '${data.count}',
          numeric: true,
          bold: true,
        ),
        SizedBox(height: t.gap),
        if (data.isEmpty)
          DocumentEmptyNote(context: doc)
        else
          DocumentTable(
            context: doc,
            columns: _columns,
            rows: data.lines.map(_cells).toList(),
            totals: [
              '',
              '',
              '',
              'total'.tr(),
              data.totalReceipt,
              data.totalPayment,
              '',
            ],
          ),
        SizedBox(height: t.gap),
        DocumentInfoRow(
          context: doc,
          label: 'net_movement'.tr(),
          value: data.net,
          numeric: true,
          bold: true,
        ),
        DocumentFooter(context: doc),
      ],
    );
  }
}
