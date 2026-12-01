import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart'
    show DocumentReportFilters;
import 'package:one_pos/features/main_reports/invoices_profit/presentation/screens/invoice_profit_results_screen.dart';

void main() {
  test('results are labelled with the selected period', () {
    final label = InvoiceProfitResultsScreen.dateRangeLabel(
      DocumentReportFilters(
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 11, 30),
      ),
      const [],
    );
    expect(label, '01/01/2026 - 30/11/2026');
  });

  test('without a period and without row dates there is no dangling range', () {
    expect(InvoiceProfitResultsScreen.dateRangeLabel(null, const []), '');
  });
}
