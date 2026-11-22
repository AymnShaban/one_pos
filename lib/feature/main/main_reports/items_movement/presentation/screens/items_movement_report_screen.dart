import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';
import '../../items_movement_import.dart';

class ItemMovementScreen extends StatelessWidget {
  const ItemMovementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ItemMovementBloc>(
          create: (_) => getIt<ItemMovementBloc>(),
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
        BlocProvider<MTIReportSourceBloc>(
          create: (_) =>
              getIt<MTIReportSourceBloc>()..add(LoadMTIReportSources()),
        ),
      ],
      child: const ItemMovementFiltersScreen(),
    );
  }
}

class ItemMovementFiltersScreen extends StatefulWidget {
  const ItemMovementFiltersScreen({super.key});

  @override
  State<ItemMovementFiltersScreen> createState() =>
      _ItemMovementFiltersScreenState();
}

class _ItemMovementFiltersScreenState
    extends State<ItemMovementFiltersScreen> {
  late DateTime fromDate;
  late DateTime toDate;

  ProductModel? selectedProduct;
  GroupModel? selectedGroup;
  StoreModel? selectedStore;
  CostCenterModel? selectedCostCenter;
  CurrencyModel? selectedCurrency;
  List<MTIReportSourceModel> selectedSources = [];
  ItemMovementReportOptions options = const ItemMovementReportOptions();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    fromDate = DateTime(now.year, now.month, 1);
    toDate = now;
  }

  void _applyFilters() {
    if (selectedProduct == null) {
      context.showErrorMessage('please_select_product'.tr());
      return;
    }

    final request = ItemMovementRequestModel.create(
      fromDate: fromDate,
      toDate: toDate,
      materialId: selectedProduct?.mtid ?? '',
      groupId: selectedGroup?.groupID ?? '',
      storeId: selectedStore?.id.toString() ?? '',
      costCenterId: selectedCostCenter?.coID.toString() ?? '',
      sources: selectedSources.map((e) => e.supposeType).toList(),
      currencyIndex: selectedCurrency?.currencyID ?? 0,
      isGroup: options.isGroup,
      zeroValueOnly: options.zeroValueOnly,
      showQtyPrevBalance: options.showQtyPrevBalance,
      isMaterialMotionAnalysis: options.isMaterialMotionAnalysis,
      isPriceRelatedTotalWeight: options.isPriceRelatedTotalWeight,
      isCustomerMaterialMotion: options.isCustomerMaterialMotion,
      showSerials: options.showSerials,
      expireDate: options.expireDate,
      explanationItem: options.explanationItem,
      maxPurchaseFromAdditions: options.maxPurchaseFromAdditions,
      arabic: options.arabic,
    );

    context.read<ItemMovementBloc>().add(
      LoadItemMovementReport(request: request),
    );
  }

  void _onReportStateChanged(
    BuildContext context,
    BaseState<ItemMovementResponseModel> state,
  ) {
    if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_report'.tr(),
      );
      return;
    }
    if (state.status != Status.success) return;

    final data = state.data;
    if (data == null || data.items.isEmpty) {
      context.showErrorMessage(state.data?.message ?? 'no_data_found'.tr());
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemMovementDetailsScreen(
          reportData: data,
          fromDate: fromDate,
          toDate: toDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ItemMovementBloc, BaseState<ItemMovementResponseModel>>(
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
            title: 'item_movement_report'.tr(),
            subtitle: 'select_filters_for_item_movement_report'.tr(),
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
        MTIReportSourcesField(
          selectedSources: selectedSources,
          onChanged: (sources) => setState(() => selectedSources = sources),
        ),
        SizedBox(height: 16.h),
        ItemMovementOptionsCard(
          options: options,
          onChanged: (value) => setState(() => options = value),
        ),
        SizedBox(height: 80.h),
      ],
    );
  }
}
