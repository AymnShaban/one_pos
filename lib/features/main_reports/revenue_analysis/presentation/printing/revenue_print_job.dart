import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../../core/utils/number_format.dart';
import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/presentation/widgets/analysis/analysis_month_formatter.dart';
import '../../data/models/revenue_report_response_model.dart';
import 'revenue_document.dart';

class RevenuePrintJob {
  const RevenuePrintJob._();

  static RevenueDocumentData data(
    RevenueReportResponseModel report,
    DocumentReportFilters filters,
  ) {
    final months = report.monthlyTotals.keys.toList()..sort();
    DocumentFilterEntry month(String key, double v) => DocumentFilterEntry(
      label: AnalysisMonthFormatter.monthYearFromKey(key),
      value: formatNumber(v),
    );
    return RevenueDocumentData(
      filters: filters,
      dataMonths: months.isEmpty
          ? ''
          : '${AnalysisMonthFormatter.monthYearFromKey(months.first)} - '
                '${AnalysisMonthFormatter.monthYearFromKey(months.last)}',
      grandTotal: formatNumber(report.grandTotal),
      monthlyTotals: months
          .map((m) => month(m, report.monthlyTotals[m] ?? 0))
          .toList(),
      accounts: report.accounts
          .map(
            (a) => RevenueAccountLine(
              name: a.accountName,
              total: formatNumber(a.total),
              months: a.periodValues.entries
                  .map((e) => month(e.key, e.value))
                  .toList(),
            ),
          )
          .toList(),
    );
  }

  static DocumentPrintJob build(
    DocumentContext doc, {
    required RevenueReportResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final d = data(report, filters);
    return DocumentPrintJob(
      type: PrintableDocumentType.revenueAnalysisReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: d.isEmpty,
      builder: (c) => RevenueDocument(doc: c, data: d),
    );
  }

  static DocumentReportFilters filters({
    required DateTime fromDate,
    required DateTime toDate,
    required String? accountName,
    required String periodType,
    required bool detailedCostCenters,
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      DocumentReportFilters.entry('account', accountName),
      DocumentReportFilters.entry('period_type', periodType.tr()),
      DocumentReportFilters.flag('detailed_cost_centers', detailedCostCenters),
    ]),
  );
}
