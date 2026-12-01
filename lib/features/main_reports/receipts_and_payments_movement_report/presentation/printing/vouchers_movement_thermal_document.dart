import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../document_printing/document_printing_imports.dart';
import 'vouchers_movement_document_data.dart';

class VouchersMovementThermalDocument extends StatelessWidget {
  const VouchersMovementThermalDocument({
    super.key,
    required this.doc,
    required this.data,
  });

  final DocumentContext doc;

  final VouchersMovementDocumentData data;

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
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        if (data.isEmpty) DocumentEmptyNote(context: doc),
        ...data.lines.map((line) => _VoucherLineBlock(doc: doc, line: line)),
        SizedBox(height: t.gap),
        DocumentDivider(context: doc, solid: true),
        DocumentInfoRow(
          context: doc,
          label: 'total_receipt'.tr(),
          value: data.totalReceipt,
          numeric: true,
          bold: true,
        ),
        DocumentInfoRow(
          context: doc,
          label: 'total_payment'.tr(),
          value: data.totalPayment,
          numeric: true,
          bold: true,
        ),
        DocumentDivider(context: doc),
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

class _VoucherLineBlock extends StatelessWidget {
  const _VoucherLineBlock({required this.doc, required this.line});

  final DocumentContext doc;

  final VouchersMovementLine line;

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    final kind = (line.isReceipt ? 'receipt' : 'payment').tr();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('${line.type}  #${line.number}', style: t.bodyBold),
              ),
              SizedBox(width: t.gap),
              DocumentNumber(line.signedAmount, style: t.bodyBold),
            ],
          ),
          Text('${line.date}  •  $kind', style: t.smallStyle),
          Text(line.account, style: t.bodyStyle),
          ...line.details.map(
            (d) => DocumentInfoRow(
              context: doc,
              label: d.label,
              value: d.value,
              small: true,
            ),
          ),
          DocumentInfoRow(
            context: doc,
            label: 'posted'.tr(),
            value: line.posted,
            small: true,
          ),
          SizedBox(height: t.gap / 2),
          DocumentDivider(context: doc),
        ],
      ),
    );
  }
}
