import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/di/services_imports.dart';
import '../../item_profit_import.dart';
import '../widgets/filter_content_widget.dart';
import '../printing/item_profit_print_job.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentReportFilters;
import 'package:one_pos/core/widgets/feedback/feedback.dart';
import '../../../../../core/localization/app_languages.dart';

typedef _ReportState = BaseState<ItemProfitResponseModel>;

class ItemProfitScreen extends StatelessWidget {
  const ItemProfitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BranchesBloc>(create: (_) => getIt<BranchesBloc>()),
        BlocProvider<ItemProfitBloc>(
          create: (_) =>
              ItemProfitBloc(dataSource: getIt<MainReportsDataSource>()),
        ),
      ],
      child: const ItemProfitFiltersScreen(),
    );
  }
}

class ItemProfitFiltersScreen extends StatefulWidget {
  const ItemProfitFiltersScreen({super.key});

  @override
  State<ItemProfitFiltersScreen> createState() =>
      _ItemProfitFiltersScreenState();
}

class _ItemProfitFiltersScreenState extends State<ItemProfitFiltersScreen> {
  DateTime fromDate = ReportPeriod.yearToDateStart();
  DateTime toDate = ReportPeriod.yearToDateEnd();
  bool costZero = false;
  bool costEqualsSale = false;
  bool costGreaterThanSale = false;
  bool showReturns = false;
  bool hideClient = false;
  bool clientBranch = false;
  DocumentReportFilters? _sentFilters;

  @override
  void initState() {
    super.initState();
    context.read<BranchesBloc>().add(const LoadBranches());
  }

  PriceTypeModel salePrice = priceTypes.first;
  PriceTypeModel costPrice = priceTypes.first;

  static bool _isLoading(_ReportState state) => state.status == Status.loading;

  bool get _requestInFlight => _isLoading(context.read<ItemProfitBloc>().state);

  void _resetFilters() {
    if (_requestInFlight) return;
    setState(() {
      fromDate = ReportPeriod.yearToDateStart();
      toDate = ReportPeriod.yearToDateEnd();
      costZero = false;
      costEqualsSale = false;
      costGreaterThanSale = false;
      showReturns = false;
      hideClient = false;
      clientBranch = false;
      salePrice = priceTypes.first;
      costPrice = priceTypes.first;
    });
  }

  void _applyFilters() {
    if (_requestInFlight) return;

    final branchState = context.read<BranchesBloc>().state;

    if (branchState.selectedBranchIds.isEmpty) {
      AppSnackBar.show(
        context,
        'select_branch'.tr(),
        type: AppSnackBarType.warning,
      );
      return;
    }

    final request = ItemProfitRequestModel(
      startDate: fromDate.toUtc().toIso8601String(),
      endDate: DateTime(
        toDate.year,
        toDate.month,
        toDate.day,
      ).toIso8601String(),
      branchIds: branchState.branchIdsToSend,
      payTypes: const [],
      bsrCodes: const [],
      priceTypeIndex: priceTypes.indexOf(salePrice),
      costTypeIndex: priceTypes.indexOf(costPrice),
      showReturn: showReturns,
      showWithoutCustomer: hideClient,
      showCustomerBranch: clientBranch,
      filterCostZero: costZero,
      filterCostEqSale: costEqualsSale,
      filterCostBigSale: costGreaterThanSale,
      language: AppLanguages.backendCode(context.locale.languageCode),
    );

    _sentFilters = ItemProfitPrintJob.capture(
      context,
      fromDate: fromDate,
      toDate: toDate,
      salePrice: salePrice,
      costPrice: costPrice,
      flags: {
        'show_returns': showReturns,
        'without_customer': hideClient,
        'customer_branch': clientBranch,
        'filter_cost_zero': costZero,
        'filter_cost_equals_sale': costEqualsSale,
        'filter_cost_bigger_sale': costGreaterThanSale,
      },
    );
    context.read<ItemProfitBloc>().add(LoadItemProfitReport(request: request));
  }

  void _onReportStateChanged(BuildContext context, _ReportState state) {
    if (state.status == Status.success && state.data != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ItemProfitResultsScreen(
            reportData: state.data!,
            filters: _sentFilters,
            autoPrint: true,
          ),
        ),
      );
    }

    if (state.status == Status.failure && state.errorMessage != null) {
      AppSnackBar.show(
        context,
        state.errorMessage!,
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ItemProfitBloc, _ReportState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.slateBg,
        appBar: ReportAppBar(
          title: "item_profit_report".tr(),
          subtitle: "query_options".tr(),
          icon: Icons.inventory_2,
        ),
        body: ReportLoadingBody<ItemProfitBloc, _ReportState>(
          isLoading: _isLoading,
          child: BlocSelector<ItemProfitBloc, _ReportState, bool>(
            selector: _isLoading,
            builder: (_, isLoading) => _buildFilters(isLoading),
          ),
        ),
        bottomNavigationBar: BlocSelector<ItemProfitBloc, _ReportState, bool>(
          selector: _isLoading,
          builder: (_, isLoading) => FilterBottomBar(
            isLoading: isLoading,
            primaryLabel: 'show_report'.tr(),
            primaryIcon: Icons.receipt_long,
            onPrimary: _applyFilters,
            secondaryLabel: 'reset'.tr(),
            onSecondary: _resetFilters,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(bool isLoading) {
    return FilterContentWidget(
      fromDate: fromDate,
      toDate: toDate,
      costZero: costZero,
      costEqualsSale: costEqualsSale,
      costGreaterThanSale: costGreaterThanSale,
      showReturns: showReturns,
      hideClient: hideClient,
      clientBranch: clientBranch,
      salePrice: salePrice,
      costPrice: costPrice,
      isLoading: isLoading,
      onFromDateChanged: (date) => setState(() => fromDate = date),
      onToDateChanged: (date) => setState(() => toDate = date),
      onCostZeroChanged: (value) => setState(() => costZero = value),
      onCostEqualsSaleChanged: (value) =>
          setState(() => costEqualsSale = value),
      onCostGreaterThanSaleChanged: (value) =>
          setState(() => costGreaterThanSale = value),
      onShowReturnsChanged: (value) => setState(() => showReturns = value),
      onHideClientChanged: (value) => setState(() => hideClient = value),
      onClientBranchChanged: (value) => setState(() => clientBranch = value),
      onSalePriceChanged: (value) => setState(() => salePrice = value),
      onCostPriceChanged: (value) => setState(() => costPrice = value),
    );
  }
}
