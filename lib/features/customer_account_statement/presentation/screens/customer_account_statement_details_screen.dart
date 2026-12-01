import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../../../core/widgets/report/report_widgets.dart';
import '../../data/models/customer_account_response_model.dart';
import '../widgets/statement_results_widgets.dart';
import '../widgets/statement_transaction_card.dart';
import '../widgets/statement_account_switcher.dart';
import '../printing/statement_print_job.dart';
import '../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../main_reports/shared/printing/report_print_helpers.dart';

class ClientStatementResultsScreen extends StatefulWidget {
  final List<CustomerAccountStatementResponseModel> statements;
  final DateTime fromDate;
  final DateTime toDate;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const ClientStatementResultsScreen({
    super.key,
    required this.statements,
    required this.fromDate,
    required this.toDate,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<ClientStatementResultsScreen> createState() =>
      _ClientStatementResultsScreenState();
}

class _ClientStatementResultsScreenState
    extends State<ClientStatementResultsScreen> {
  late List<CustomerAccountStatementItemModel> _items;
  late StatementTotals _totals;
  int _selected = 0;

  CustomerAccountStatementResponseModel get _account =>
      widget.statements[_selected];

  @override
  void initState() {
    super.initState();
    _computeTotals();
  }

  @override
  void didUpdateWidget(covariant ClientStatementResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statements != widget.statements) {
      _selected = 0;
      _computeTotals();
    }
  }

  void _select(int index) => setState(() {
    _selected = index;
    _computeTotals();
  });

  void _computeTotals() {
    _items = _account.customerAccountsReportResultDtos;
    _totals = StatementTotals.fromItems(_items);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: 'client_statement'.tr(),
        subtitle: statementAccountName(_account, context.isArabic),
        icon: Icons.account_balance_wallet,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => StatementPrintJob.build(
              ReportPrintHelpers.context(c),
              statements: widget.statements,
              filters:
                  widget.filters ??
                  DocumentReportFilters(
                    fromDate: widget.fromDate,
                    toDate: widget.toDate,
                  ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.statements.length > 1)
                    StatementAccountSwitcher(
                      accounts: widget.statements,
                      selected: _selected,
                      onSelected: _select,
                    ),
                  StatementSummaryHeader(
                    fromDate: widget.fromDate,
                    toDate: widget.toDate,
                    count: _totals.count,
                  ),
                  StatementKpiGrid(totals: _totals),
                  SizedBox(height: 16.h),
                  ReportListHeader(
                    title: 'transactions'.tr(),
                    trailing: '${_totals.count} ${'transactions'.tr()}',
                  ),
                  StatementBalanceCard(
                    label: 'opening_balance'.tr(),
                    amount: _totals.openingBalance,
                    accentColor: AppColors.amber,
                    backgroundColor: AppColors.amberBg,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    StatementTransactionCard(item: items[index]),
                childCount: items.length,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverToBoxAdapter(
              child: StatementBalanceCard(
                label: 'closing_balance'.tr(),
                amount: _totals.closingBalance,
                accentColor: AppColors.blue,
                backgroundColor: AppColors.blueBg,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ReportNetMovementBar(
        net: _totals.netMovement,
        formattedNet: StatementFormatters.currency(_totals.netMovement),
      ),
    );
  }
}
