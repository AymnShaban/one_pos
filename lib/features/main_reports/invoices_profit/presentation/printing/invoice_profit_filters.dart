import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart'
    show DocumentFilterEntry, DocumentReportFilters;
import '../../invoice_profit_imports.dart';
import '../widgets/invoice_profit_advanced_options.dart';

export '../../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;

class InvoiceProfitFilters {
  const InvoiceProfitFilters._();

  static const Map<String, String> _groups = {
    'pattern': 'pattern',
    'customer': 'group_customer',
    'date': 'group_date',
  };

  static Future<void> openResults(
    BuildContext context,
    InvoiceProfitResponseModel data,
    DocumentReportFilters? filters,
  ) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => InvoiceProfitResultsScreen(
        reportData: data,
        filters: filters,
        autoPrint: true,
      ),
    ),
  );

  static String _pick(bool isAr, String ar, String en) =>
      isAr || en.trim().isEmpty ? ar : en;

  static DocumentReportFilters capture(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
    required InvoiceProfitAdvancedOptions options,
    required List<int> selectedBsrCodes,
  }) {
    final isAr = context.isArabic;
    const e = DocumentReportFilters.entry;
    final customer = context.read<CustomersBloc>().state.selectedCustomer;
    final account = context
        .read<ParentAccountsBloc>()
        .state
        .selectedParentAccount;
    final costCenter = context.read<CostCentersBloc>().state.selectedCostCenter;
    final currencies = context.read<CurrenciesBloc>().state;
    final currency = currencies.selectedCurrency;
    final payWay = context.read<PayWaysBloc>().state.selectedPayWay;
    final branch = context.read<BranchesBloc>().state.selectedBranch;
    final sources = context.read<BillSourcesBloc>().state;
    final sourceNames = sources.isAllSelected
        ? 'live_sales_report.all'.tr()
        : sources.billSources
              .where((s) => selectedBsrCodes.contains(s.code))
              .map((s) => _pick(isAr, s.arName, s.latinName))
              .join(', ');
    final enabled = <String, bool>{
      'show_remaining': options.showRemaining,
      'zero_invoices': options.zeroInvoices,
      'cost_from_last_purchase': options.costFromLastPurchase,
      'free_cost': options.freeCost,
      'show_paid': options.showPaid,
      'show_client_branch': options.showClientBranch,
      'total_weight': options.totalWeight,
      'hide_discount': options.hideDiscount,
      'total_reps': options.totalReps,
    }.entries.where((o) => o.value).map((o) => o.key.tr()).join(', ');
    return DocumentReportFilters(
      fromDate: fromDate,
      toDate: toDate,
      entries: DocumentFilterEntry.compact([
        e(
          'branch',
          branch == null ? null : _pick(isAr, branch.braName, branch.braEName),
        ),
        e(
          'customer_name',
          customer == null
              ? null
              : _pick(isAr, customer.acName, customer.acEName),
        ),
        e(
          'account',
          account == null ? null : _pick(isAr, account.acName, account.acEName),
        ),
        e('rep', context.read<EmployeesBloc>().state.selectedEmployee?.empName),
        e(
          'cost_center',
          isAr ? costCenter?.codeAndArabicName : costCenter?.codeAndEnglishName,
        ),
        e(
          'currency',
          currency == null
              ? null
              : _pick(isAr, currency.currencyName, currency.currencyEName),
        ),
        e(
          'exchange_rate',
          (currencies.selectedExchangeRate ?? 1.0) == 1.0
              ? null
              : '${currencies.selectedExchangeRate}',
        ),
        e(
          'payment_method',
          payWay == null ? null : _pick(isAr, payWay.name_PW, payWay.eName_PW),
        ),
        e('user', context.read<UsersBloc>().state.selectedUserName),
        e('bill_source', sourceNames),
        e('view_mode', options.viewMode.tr()),
        e('sort_by', options.sortBy.tr()),
        e('group_by', _groups[options.groupBy]?.tr()),
        e(
          'discount_percent',
          options.discountPercent == 0 ? null : '${options.discountPercent}',
        ),
        e('report_options', enabled),
      ]),
    );
  }
}
