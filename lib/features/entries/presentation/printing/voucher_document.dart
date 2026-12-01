import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../document_printing/document_printing_imports.dart';

class VoucherDocumentData {
  const VoucherDocumentData({
    required this.isReceipt,
    required this.number,
    required this.date,
    required this.amount,
    required this.details,
    this.notes = '',
  });

  final bool isReceipt;
  final String number;
  final String date;
  final String amount;
  final List<DocumentFilterEntry> details;
  final String notes;

  String get titleKey => isReceipt ? 'receipt_vouchers' : 'payment_vouchers';
}

class VoucherDocument extends StatelessWidget {
  const VoucherDocument({super.key, required this.doc, required this.data});

  final DocumentContext doc;

  final VoucherDocumentData data;

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return DocumentPage(
      context: doc,
      children: [
        DocumentHeader(context: doc, title: data.titleKey.tr()),
        DocumentInfoRow(
          context: doc,
          label: 'voucher_number'.tr(),
          value: data.number,
          numeric: true,
          bold: true,
        ),
        DocumentInfoRow(
          context: doc,
          label: 'date'.tr(),
          value: data.date,
          numeric: true,
        ),
        SizedBox(height: t.gap / 2),
        DocumentDivider(context: doc, solid: true),
        SizedBox(height: t.gap),
        Text('amount'.tr(), textAlign: TextAlign.center, style: t.bodyStyle),
        DocumentNumber(
          data.amount,
          align: TextAlign.center,
          style: t.titleStyle.copyWith(fontSize: t.title * 1.2),
        ),
        SizedBox(height: t.gap),
        DocumentDivider(context: doc),
        ...data.details.map(
          (d) => DocumentInfoRow(context: doc, label: d.label, value: d.value),
        ),
        if (data.notes.isNotEmpty) ...[
          DocumentSectionTitle(context: doc, text: 'notes'.tr()),
          Text(data.notes, style: t.bodyStyle),
        ],
        SizedBox(height: t.gap * 4),
        Row(
          children: [
            Expanded(
              child: _Signature(
                doc: doc,
                labelKey: 'document_printing.receiver_signature',
              ),
            ),
            SizedBox(width: t.gap * 2),
            Expanded(
              child: _Signature(
                doc: doc,
                labelKey: 'document_printing.accountant_signature',
              ),
            ),
          ],
        ),
        DocumentFooter(context: doc),
      ],
    );
  }
}

class _Signature extends StatelessWidget {
  const _Signature({required this.doc, required this.labelKey});

  final DocumentContext doc;

  final String labelKey;

  @override
  Widget build(BuildContext context) {
    final t = doc.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: t.gap * 3),
        DocumentDivider(context: doc),
        Text(labelKey.tr(), textAlign: TextAlign.center, style: t.smallStyle),
      ],
    );
  }
}
