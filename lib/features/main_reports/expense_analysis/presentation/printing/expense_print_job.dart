import '../../../../../core/utils/number_format.dart';
import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/presentation/widgets/analysis/analysis_monthly_chart_data.dart';
import '../../../shared/presentation/widgets/analysis/analysis_month_formatter.dart';
import '../../data/models/expense_report_response_model.dart';
import 'expense_document.dart';

class ExpensePrintJob {
  const ExpensePrintJob._();

  static String _f(double v) => formatNumber(v, decimals: 3);

  static ExpenseDocumentData data(
    ExpenseReportResponseModel report,
    DocumentReportFilters filters,
  ) {
    final chart = AnalysisMonthlyChartData.fromTotals(report.monthlyTotals);
    final months = chart.sortedMonths;
    DocumentFilterEntry month(String key, double v) => DocumentFilterEntry(
      label: AnalysisMonthFormatter.monthYearFromKey(key),
      value: _f(v),
    );
    return ExpenseDocumentData(
      filters: filters,
      dataMonths: months.isEmpty
          ? ''
          : '${AnalysisMonthFormatter.monthYearFromKey(months.first)} - '
                '${AnalysisMonthFormatter.monthYearFromKey(months.last)}',
      grandTotal: _f(report.grandTotal),
      monthlyTotals: months
          .map((m) => month(m, report.monthlyTotals[m] ?? 0))
          .toList(),
      accounts: report.accounts
          .map(
            (a) => ExpenseAccountLine(
              name: a.accountName,
              total: _f(a.total),
              months: months
                  .map((m) => month(m, a.periodValues[m] ?? 0))
                  .toList(),
            ),
          )
          .toList(),
    );
  }

  static DocumentPrintJob build(
    DocumentContext doc, {
    required ExpenseReportResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final d = data(report, filters);
    return DocumentPrintJob(
      type: PrintableDocumentType.expenseAnalysisReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: d.isEmpty,
      builder: (c) => ExpenseDocument(doc: c, data: d),
    );
  }

  static DocumentReportFilters filters({
    required DateTime fromDate,
    required DateTime toDate,
    required String? accountName,
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      DocumentReportFilters.entry('account', accountName),
    ]),
  );
}
