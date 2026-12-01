import '../../../../document_printing/document_printing_imports.dart';
import '../../../../receipt_designer/data/datasources/receipt_template_store.dart';
import '../../receipts_and_payments_movement_report_import.dart';
import 'vouchers_movement_a4_document.dart';
import 'vouchers_movement_document_data.dart';
import 'vouchers_movement_filters.dart';
import 'vouchers_movement_thermal_document.dart';

class VouchersMovementPrintJob {
  const VouchersMovementPrintJob._();

  static DocumentPrintJob create(
    BuildContext context, {
    required EtMovementReportResponseModel report,
    required VouchersMovementFilterSnapshot filters,
  }) => build(
    DocumentContext.load(
      GetIt.instance<ReceiptTemplateStore>(),
      isAr: context.isArabic,
      rtl: context.isRtl,
    ),
    report: report,
    filters: filters,
  );

  static DocumentPrintJob build(
    DocumentContext doc, {
    required EtMovementReportResponseModel report,
    required VouchersMovementFilterSnapshot filters,
  }) {
    final data = VouchersMovementDocumentData.from(
      report,
      filters,
      isAr: doc.isAr,
    );
    return DocumentPrintJob(
      type: PrintableDocumentType.vouchersMovementReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: data.isEmpty,
      builder: (c) => c.isThermal
          ? VouchersMovementThermalDocument(doc: c, data: data)
          : VouchersMovementA4Document(doc: c, data: data),
    );
  }
}
