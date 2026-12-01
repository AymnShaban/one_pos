import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../document_printing/document_printing_imports.dart';
import '../../../receipt_designer/data/datasources/receipt_template_store.dart';
import '../branches/branches_import.dart';
import '../presentation/widgets/report_branch_filter.dart';

class ReportPrintHelpers {
  const ReportPrintHelpers._();

  static DocumentFilterEntry? branches(BranchesState state, bool isAr) {
    final names = state.branches
        .where((b) => state.selectedBranchIds.contains(b.id))
        .map((b) => ReportBranchFilter.branchLabel(b, isAr))
        .toList();
    if (names.isEmpty) return null;
    final all = names.length == state.branches.length && names.length > 1;
    return DocumentReportFilters.entry(
      'branch',
      all ? 'live_sales_report.all'.tr() : names.join(', '),
    );
  }

  static DocumentContext context(BuildContext context) => DocumentContext.load(
    GetIt.instance<ReceiptTemplateStore>(),
    isAr: context.isArabic,
    rtl: context.isRtl,
  );

  static String periodLine(String period) =>
      '${'document_printing.report_period'.tr()}: '
      '${DocumentDates.isolate(period)}';
}
