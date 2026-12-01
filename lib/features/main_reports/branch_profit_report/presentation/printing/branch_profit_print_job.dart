import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';
import '../../branch_profit_import.dart';
import 'branch_profit_document.dart';
import 'branch_profit_document_data.dart';

class BranchProfitPrintJob {
  const BranchProfitPrintJob._();

  static DocumentPrintJob build(
    DocumentContext doc, {
    required BranchProfitResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final data = BranchProfitDocumentData.from(
      report,
      filters: filters,
      isAr: doc.isAr,
    );
    return DocumentPrintJob(
      type: PrintableDocumentType.branchProfitReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: data.isEmpty,
      builder: (c) => BranchProfitDocument(doc: c, data: data),
    );
  }

  static DocumentReportFilters capture(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
    required bool byAccount,
    required bool orderByBranch,
    required DateTime? dailyFrom,
    required DateTime? dailyTo,
    required BranchProfitOptions options,
  }) {
    final isAr = context.isArabic;
    String choice(bool v, String yes, String no) => (v ? yes : no).tr();
    return DocumentReportFilters(
      fromDate: fromDate,
      toDate: toDate,
      entries: DocumentFilterEntry.compact([
        ReportPrintHelpers.branches(context.read<BranchesBloc>().state, isAr),
        DocumentReportFilters.entry(
          'display_level',
          choice(byAccount, 'by_account', 'by_cost_center'),
        ),
        DocumentReportFilters.entry(
          'order_by',
          choice(orderByBranch, 'order_by_branch', 'order_by_month'),
        ),
        if (dailyFrom != null && dailyTo != null)
          DocumentReportFilters.entry(
            'daily_sales',
            DocumentDates.range(dailyFrom, dailyTo),
          ),
        ...options.getOptions().map(
          (o) => DocumentReportFilters.flag(o.label, o.value),
        ),
      ]),
    );
  }
}
