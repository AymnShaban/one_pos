part of '../../live_sales_report_imports.dart';

class LiveSalesReportScreen extends StatelessWidget {
  const LiveSalesReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SalesBranchBloc>(
          create: (_) => GetIt.instance<SalesBranchBloc>(),
        ),
        BlocProvider<LiveSalesReportBloc>(
          create: (_) => GetIt.instance<LiveSalesReportBloc>(),
        ),
        BlocProvider<DelegateBloc>(
          create: (_) => GetIt.instance<DelegateBloc>(),
        ),
      ],
      child: const _LiveSalesReportView(),
    );
  }
}

class _LiveSalesReportView extends StatefulWidget {
  const _LiveSalesReportView();

  @override
  State<_LiveSalesReportView> createState() => _LiveSalesReportViewState();
}

class _LiveSalesReportViewState extends State<_LiveSalesReportView> {
  late DateTime _fromDate;
  late DateTime _toDate;
  final Set<int> _selectedBranchIds = {};
  final Set<int> _selectedDelegateIds = {};
  final _LiveSalesRun _run = _LiveSalesRun();
  bool _showByBranchCurrency = false;
  bool _showWeight = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, now.day);
    _toDate = _fromDate;
    context.read<SalesBranchBloc>().add(const LoadBranches());
    context.read<DelegateBloc>().add(const LoadDelegates());
  }

  void _selectAllBranches(List<BranchModel> all) {
    setState(() {
      _selectedBranchIds
        ..clear()
        ..addAll(all.map((b) => b.branchId));
    });
  }

  void _toggleBranch(int id) {
    setState(() {
      if (!_selectedBranchIds.remove(id)) _selectedBranchIds.add(id);
    });
  }

  bool _isAllSelected(List<BranchModel> all) =>
      all.isNotEmpty && _selectedBranchIds.length == all.length;

  void _selectAllDelegates(List<DelegateModel> all) {
    setState(() {
      _selectedDelegateIds
        ..clear()
        ..addAll(all.map((d) => d.empId));
    });
  }

  void _toggleDelegate(int id) {
    setState(() {
      if (!_selectedDelegateIds.remove(id)) _selectedDelegateIds.add(id);
    });
  }

  void _onOptionChanged(_OptionKind kind, bool value) {
    setState(() {
      switch (kind) {
        case _OptionKind.branchCurrency:
          _showByBranchCurrency = value;
        case _OptionKind.weight:
          _showWeight = value;
      }
    });
  }

  void _preview(BuildContext context) {
    if (_selectedBranchIds.isEmpty && _selectedDelegateIds.isEmpty) {
      AppSnackBar.show(
        context,
        'live_sales_report.select_branch_or_seller'.tr(),
        type: AppSnackBarType.warning,
      );
      return;
    }
    final all = context.read<SalesBranchBloc>().state.items;
    final allDelegates = context.read<DelegateBloc>().state.items;

    final branchesMode = _selectedBranchIds.isNotEmpty;
    final allSellersSelected = !branchesMode
        ? _selectedDelegateIds.length == allDelegates.length
        : true;
    final allBranchesSelected = branchesMode ? _isAllSelected(all) : true;

    final branchIdsToSend = _selectedBranchIds.isNotEmpty
        ? _selectedBranchIds.toList()
        : all.map((b) => b.branchId).toList();
    final delegateIdsToSend = _selectedDelegateIds.isNotEmpty
        ? _selectedDelegateIds.toList()
        : allDelegates.map((d) => d.empId).toList();

    final nameById = {for (final d in allDelegates) d.empId: d.empName};
    final isAr = context.isArabic;
    final filters = LiveSalesPrintJob.filters(
      fromDate: _fromDate,
      toDate: _toDate,
      branches: all
          .where((b) => _selectedBranchIds.contains(b.branchId))
          .map((b) => isAr ? b.branchArName : b.branchEnName)
          .toList(),
      sellers: _selectedDelegateIds.map((id) => nameById[id] ?? '').toList(),
      branchCurrency: _showByBranchCurrency,
      weight: _showWeight,
    );
    _run
      ..filters = filters
      ..sellerHeaders = branchesMode
          ? const []
          : delegateIdsToSend.map((id) => nameById[id] ?? '').toList();

    context.read<LiveSalesReportBloc>().add(
      LoadLiveSalesReport(
        fromDate: _fromDate,
        toDate: _toDate,
        branchIds: branchIdsToSend,
        delegateIds: delegateIdsToSend,
        allBranchesChecked: allBranchesSelected,
        allSalesManChecked: allSellersSelected,
        showSalesManChecked: !branchesMode,
        weightChecked: _showWeight,
        showByBranchCurrencyChecked: _showByBranchCurrency,
        cultureName: AppLanguages.backendCode(context.locale.languageCode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: 'live_sales_report.title'.tr(),
        subtitle: 'home.live_sales_subtitle'.tr(),
        icon: Icons.point_of_sale,
        accentColor: AppColors.red,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12.w),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _BranchesCard(
                    enabled: _selectedDelegateIds.isEmpty,
                    disabledHint: 'live_sales_report.disabled_by_sellers'.tr(),
                    selectedIds: _selectedBranchIds,
                    onSelectAll: _selectAllBranches,
                    onToggle: _toggleBranch,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _DelegatesCard(
                    enabled: _selectedBranchIds.isEmpty,
                    disabledHint: 'live_sales_report.disabled_by_branches'.tr(),
                    selectedIds: _selectedDelegateIds,
                    onSelectAll: _selectAllDelegates,
                    onToggle: _toggleDelegate,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            _OptionsCard(
              showInBranchCurrency: _showByBranchCurrency,
              showWeight: _showWeight,
              onChanged: _onOptionChanged,
            ),
            SizedBox(height: 12.h),
            _DateRangeCard(
              fromDate: _fromDate,
              toDate: _toDate,
              onFromPicked: (d) => setState(() => _fromDate = d),
              onToPicked: (d) => setState(() => _toDate = d),
              onPreview: () => _preview(context),
            ),
            SizedBox(height: 16.h),
            _ResultsSection(run: _run),
          ],
        ),
      ),
    );
  }
}
