import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions;
import '../../receipts_and_payments_movement_report_import.dart';
import 'vouchers_movement_filters.dart';
import 'vouchers_movement_print_job.dart';

class VouchersMovementActions extends StatelessWidget {
  const VouchersMovementActions({
    super.key,
    required this.report,
    this.filters,
    this.autoPrint = false,
  });

  final EtMovementReportResponseModel report;

  final VouchersMovementFilterSnapshot? filters;

  final bool autoPrint;

  VouchersMovementFilterSnapshot get _filters {
    final known = filters;
    if (known != null) return known;
    final dates = report.data.map((e) => e.etDate).toList()..sort();
    final now = DateTime.now();
    return VouchersMovementFilterSnapshot(
      fromDate: dates.isEmpty ? now : dates.first,
      toDate: dates.isEmpty ? now : dates.last,
    );
  }

  @override
  Widget build(BuildContext context) => DocumentPrintActions(
    autoPrint: autoPrint,
    jobFactory: (c) =>
        VouchersMovementPrintJob.create(c, report: report, filters: _filters),
  );
}
