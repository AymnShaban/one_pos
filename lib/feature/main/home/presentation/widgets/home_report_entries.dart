part of '../../home_imports.dart';

class HomeReportEntry {
  final String titleKey;
  final String subtitleKey;
  final String icon;
  final Color color;
  final bool highlight;
  final WidgetBuilder pageBuilder;

  const HomeReportEntry({
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.color,
    required this.pageBuilder,
    this.highlight = false,
  });

  void open(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: pageBuilder));
  }
}

const List<HomeReportEntry> homeReportEntries = [
  HomeReportEntry(
    titleKey: 'home.live_sales',
    subtitleKey: 'home.live_sales_subtitle',
    icon: AppAssets.liveSalesIcon,
    color: Color(0xffE74C3C),
    highlight: true,
    pageBuilder: _liveSalesPage,
  ),
  HomeReportEntry(
    titleKey: 'home.branch_profit',
    subtitleKey: 'home.branch_profit_subtitle',
    icon: AppAssets.netProfitsIcon,
    color: Color(0xffF5A623),
    pageBuilder: _branchProfitPage,
  ),
  HomeReportEntry(
    titleKey: 'home.invoice_profit',
    subtitleKey: 'home.invoice_profit_subtitle',
    icon: AppAssets.invoiceProfitsIcon,
    color: Color(0xff9B59B6),
    pageBuilder: _invoiceProfitPage,
  ),
  HomeReportEntry(
    titleKey: 'home.invoice_items_profit',
    subtitleKey: 'home.invoice_items_profit_subtitle',
    icon: AppAssets.invoiceItemsProfitsIcon,
    color: Color(0xff3B82F6),
    pageBuilder: _itemProfitPage,
  ),
  HomeReportEntry(
    titleKey: 'home.revenue_analysis',
    subtitleKey: 'home.revenue_analysis_subtitle',
    icon: AppAssets.revenueAnalysisIcon,
    color: Color(0xff14B8A6),
    pageBuilder: _revenueAnalysisPage,
  ),
  HomeReportEntry(
    titleKey: 'home.expenses_analysis',
    subtitleKey: 'home.expenses_analysis_subtitle',
    icon: AppAssets.expensesAnalysisIcon,
    color: Color(0xffF43F5E),
    pageBuilder: _expenseAnalysisPage,
  ),
  HomeReportEntry(
    titleKey: 'home.items_movement',
    subtitleKey: 'home.items_movement_subtitle',
    icon: AppAssets.itemsMovementIcon,
    color: Color(0xffF59E0B),
    pageBuilder: _itemMovementPage,
  ),
  HomeReportEntry(
    titleKey: 'home.vouchers_movement',
    subtitleKey: 'home.vouchers_movement_subtitle',
    icon: AppAssets.vouchersMovementIcon,
    color: Color(0xff3B82F6),
    pageBuilder: _vouchersMovementPage,
  ),
  HomeReportEntry(
    titleKey: 'home.items_inventory',
    subtitleKey: 'home.items_inventory_subtitle',
    icon: AppAssets.itemsInventoryIcon,
    color: Color(0xff10B981),
    pageBuilder: _stockTakingPage,
  ),
  HomeReportEntry(
    titleKey: 'home.items_balance_report',
    subtitleKey: 'home.items_balance_report_subtitle',
    icon: AppAssets.itemsBalanceReportIcon,
    color: Color(0xff6366F1),
    pageBuilder: _itemMovementBalancePage,
  ),
  HomeReportEntry(
    titleKey: 'home.account_statement',
    subtitleKey: 'home.account_statement_subtitle',
    icon: AppAssets.customerStatementIcon,
    color: Color(0xff0EA5E9),
    pageBuilder: _clientStatementPage,
  ),
];

Widget _liveSalesPage(BuildContext context) => const LiveSalesReportScreen();

Widget _branchProfitPage(BuildContext context) => const BranchProfitScreen();

Widget _itemProfitPage(BuildContext context) => const ItemProfitScreen();

Widget _revenueAnalysisPage(BuildContext context) =>
    const RevenueAnalysisScreen();

Widget _expenseAnalysisPage(BuildContext context) =>
    const ExpenseAnalysisScreen();

Widget _itemMovementPage(BuildContext context) => ItemMovementScreen();

Widget _itemMovementBalancePage(BuildContext context) =>
    ItemMovementBalanceScreen();

Widget _clientStatementPage(BuildContext context) =>
    const ClientStatementScreen();

Widget _stockTakingPage(BuildContext context) {
  return BlocProvider<InvoiceCubit>(
    create: (_) => getIt<InvoiceCubit>(),
    child: const BarrenStockTakingScreen(),
  );
}

Widget _invoiceProfitPage(BuildContext context) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<ParentAccountsBloc>(
        create: (_) => getIt<ParentAccountsBloc>(),
      ),
      BlocProvider<CustomersBloc>(create: (_) => getIt<CustomersBloc>()),
      BlocProvider<EmployeesBloc>(create: (_) => getIt<EmployeesBloc>()),
      BlocProvider<CostCentersBloc>(create: (_) => getIt<CostCentersBloc>()),
      BlocProvider<CurrenciesBloc>(create: (_) => getIt<CurrenciesBloc>()),
      BlocProvider<UsersBloc>(create: (_) => getIt<UsersBloc>()),
      BlocProvider(
        create: (_) => BranchesBloc(
          dataSource: getIt<ReportsLookupDataSource>(),
        ),
      ),
      BlocProvider<PayWaysBloc>(create: (_) => getIt<PayWaysBloc>()),
      BlocProvider<BillSourcesBloc>(create: (_) => getIt<BillSourcesBloc>()),
      BlocProvider<InvoiceProfitBloc>(
        create: (_) => getIt<InvoiceProfitBloc>(),
      ),
    ],
    child: const InvoiceProfitBasicFiltersScreen(),
  );
}

Widget _vouchersMovementPage(BuildContext context) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<ReceivedFromBloc>(create: (_) => getIt<ReceivedFromBloc>()),
      BlocProvider<DeliveredToBloc>(create: (_) => getIt<DeliveredToBloc>()),
      BlocProvider<ReportSourceBloc>(create: (_) => getIt<ReportSourceBloc>()),
      BlocProvider<EmployeesBloc>(create: (_) => getIt<EmployeesBloc>()),
      BlocProvider<CostCentersBloc>(create: (_) => getIt<CostCentersBloc>()),
      BlocProvider<CurrenciesBloc>(create: (_) => getIt<CurrenciesBloc>()),
      BlocProvider<BranchesBloc>(create: (_) => getIt<BranchesBloc>()),
      BlocProvider<VouchersBloc>(create: (_) => getIt<VouchersBloc>()),
    ],
    child: const VouchersBasicFiltersScreen(),
  );
}
