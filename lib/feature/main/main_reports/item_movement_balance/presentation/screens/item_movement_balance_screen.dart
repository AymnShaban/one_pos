import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';
import '../../item_movement_balance_import.dart';

class ItemMovementBalanceScreen extends StatelessWidget {
  const ItemMovementBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ItemMovementBalanceBloc>(
          create: (_) => getIt<ItemMovementBalanceBloc>(),
        ),
        BlocProvider<ProductsBloc>(
          create: (_) => getIt<ProductsBloc>()..add(const LoadProducts()),
        ),
        BlocProvider<GroupsBloc>(
          create: (_) => getIt<GroupsBloc>()..add(const LoadGroups()),
        ),
        BlocProvider<StoresBloc>(
          create: (_) => getIt<StoresBloc>()..add(const LoadStores()),
        ),
        BlocProvider<CostCentersBloc>(
          create: (_) => getIt<CostCentersBloc>()..add(LoadCostCenters()),
        ),
        BlocProvider<CurrenciesBloc>(
          create: (_) => getIt<CurrenciesBloc>()..add(LoadCurrencies()),
        ),
        BlocProvider<MaterialGroupMotionReportSourceBloc>(
          create: (_) => getIt<MaterialGroupMotionReportSourceBloc>()
            ..add(LoadMaterialGroupMotionReportSources()),
        ),
      ],
      child: const ItemMovementBalanceFiltersScreen(),
    );
  }
}

class ItemMovementBalanceFiltersScreen extends StatefulWidget {
  const ItemMovementBalanceFiltersScreen({super.key});

  @override
  State<ItemMovementBalanceFiltersScreen> createState() =>
      _ItemMovementBalanceFiltersScreenState();
}

class _ItemMovementBalanceFiltersScreenState
    extends State<ItemMovementBalanceFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;

  ProductModel? selectedProduct;
  GroupModel? selectedGroup;
  StoreModel? selectedStore;
  CostCenterModel? selectedCostCenter;
  CurrencyModel? selectedCurrency;
  List<MaterialGroupMotionReportSourceModel> selectedSources = [];
  ItemMovementBalanceReportOptions options =
      const ItemMovementBalanceReportOptions();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = DateTime(now.year, now.month, 1);
    toDate = now;
  }

  void _applyFilters() {
    final request = ItemMovementBalanceRequestModel.create(
      fromDate: fromDate,
      toDate: toDate,
      materialId: selectedProduct?.mtid ?? '',
      groupId: selectedGroup?.groupID ?? '',
      storeId: selectedStore?.id.toString() ?? '',
      costCenterId: selectedCostCenter?.coID.toString() ?? '',
      sources: selectedSources.map((e) => e.frmNum.toString()).toList(),
      arabic: options.arabic,
      showPrice: options.showPrice,
      showTotal: options.showTotal,
      groupByGroup: options.groupByGroup,
      showEmpty: options.showEmpty,
      outputAtCost: options.outputAtCost,
      lastPeriod: options.lastPeriod,
    );

    context.read<ItemMovementBalanceBloc>().add(
      LoadItemMovementBalanceReport(request: request),
    );
  }

  void _onReportStateChanged(
    BuildContext context,
    BaseState<ItemMovementBalanceResponseModel> state,
  ) {
    if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_report'.tr(),
      );
      return;
    }
    if (state.status != Status.success) return;

    final data = state.data;
    if (data == null || data.rows.isEmpty) {
      context.showErrorMessage(data?.message ?? 'no_data_found'.tr());
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemMovementBalanceDetailsScreen(
          reportData: data,
          fromDate: fromDate,
          toDate: toDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ItemMovementBalanceBloc,
        BaseState<ItemMovementBalanceResponseModel>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onReportStateChanged,
      buildWhen: (previous, current) =>
          (previous.status == Status.loading) !=
          (current.status == Status.loading),
      builder: (context, state) {
        final isLoading = state.status == Status.loading;
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: GradientAppBar(
            title: 'item_movement_balance_report'.tr(),
            subtitle: 'select_filters_for_report'.tr(),
            onBack: () => Navigator.of(context).maybePop(),
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: _buildFilters(),
              ),
              if (isLoading) const AppLoadingOverlay(),
            ],
          ),
          floatingActionButton: ReportViewFab(
            isLoading: isLoading,
            onPressed: _applyFilters,
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportInventoryFiltersSection(
          fromDate: fromDate,
          toDate: toDate,
          onFromChanged: (date) => setState(() => fromDate = date),
          onToChanged: (date) => setState(() => toDate = date),
          product: selectedProduct,
          group: selectedGroup,
          store: selectedStore,
          costCenter: selectedCostCenter,
          currency: selectedCurrency,
          onProductChanged: (v) => setState(() => selectedProduct = v),
          onGroupChanged: (v) => setState(() => selectedGroup = v),
          onStoreChanged: (v) => setState(() => selectedStore = v),
          onCostCenterChanged: (v) => setState(() => selectedCostCenter = v),
          onCurrencyChanged: (v) => setState(() => selectedCurrency = v),
        ),
        SizedBox(height: 16.h),
        ReportFilterSectionLabel('report_sources'.tr()),
        BalanceReportSourcesField(
          selectedSources: selectedSources,
          onChanged: (sources) => setState(() => selectedSources = sources),
        ),
        SizedBox(height: 16.h),
        ItemMovementBalanceOptionsCard(
          options: options,
          onChanged: (value) => setState(() => options = value),
        ),
        SizedBox(height: 80.h),
      ],
    );
  }
}
