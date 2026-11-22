part of '../../sales_imports.dart';

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  // PRN-017: one shared permission + push flow (see CLAUDE.md).
  Future<void> _openBarcodeScanner(BuildContext context) =>
      BarcodeScannerView.openWithPermission(
        context,
        onBarcodeScanned: _handleBarcodeScanned,
      );

  Future<void> _handleBarcodeScanned(String barcode) async {
    final customer = getIt<IUserCache>().getUserModel();
    if (customer == null) {
      if (mounted) {
        showCustomSnackBar(
          context,
          'please_log_in_to_add_to_cart'.tr(),
          type: AppSnackBarType.warning,
        );
      }
      return;
    }

    final result = await getIt<ProductSearchDataSource>().searchByBarcode(
      barcode,
    );
    result.fold(
      (failure) {
        if (mounted) {
          showCustomSnackBar(
            context,
            failure.message,
            type: AppSnackBarType.error,
          );
        }
      },
      (items) {
        if (items.isEmpty) {
          if (mounted) {
            showCustomSnackBar(
              context,
              'product_not_found'.tr(),
              type: AppSnackBarType.warning,
            );
          }
          return;
        }
        final item = items.first;
        getIt<AddToBasketBloc>().add(
          AddToBasket(
            AddToBasketRequest(
              customerID: customer.id,
              productID: item.productId,
              productBarcode: item.barCode,
              item: item,
              // POS-002: no explicit quantity → the basket increments an
              // existing line (or adds it with 1) instead of resetting it to 1.
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<BasketBloc>().add(const FetchBasketItems());
    context.read<BranchBloc>().add(const LoadBranches());
    context.read<InvoiceSetupBloc>().add(
      const LoadInvoiceSetupData(branchId: 0),
    );
    context.read<SalesCategoryBloc>().add(const LoadSalesCategories());
  }

  @override
  Widget build(BuildContext context) {
    return ProductListWrapper(
      child: Scaffold(
        backgroundColor: AppColors.white,

        bottomNavigationBar: const BasketBottomBar(),
        body: MultiBlocListener(
          listeners: [
            BlocListener<BranchBloc, BaseState<BranchModel>>(
              listenWhen: (p, c) =>
                  p.status != Status.success && c.status == Status.success,
              listener: (context, _) {
                final id = context.read<BranchBloc>().selectedId;
                if (id != 0) {
                  context.read<InvoiceSetupBloc>().add(
                    LoadPatternsByBranch(branchId: id),
                  );
                }
              },
            ),
            BlocListener<SalesCategoryBloc, BaseState<SalesCategoryModel>>(
              listenWhen: (prev, curr) =>
                  prev.metadata['selectedCategoryId'] !=
                  curr.metadata['selectedCategoryId'],
              listener: (context, state) {
                final id = state.metadata['selectedCategoryId'] as int?;
                context.read<SalesBloc>().add(FilterByCategory(id));
              },
            ),
            BlocListener<InvoiceSetupBloc, InvoiceSetupState>(
              listenWhen: (p, c) => p.selectedPatternId != c.selectedPatternId,
              listener: (context, state) {
                final id = state.selectedPatternId == -1
                    ? null
                    : state.selectedPatternId;
                context.read<SalesBloc>().add(SetActivePattern(id));
              },
            ),
          ],
          child: BlocBuilder<SalesBloc, BaseState<ItemModel>>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  HomeAppBar(
                    isOnline: context.read<HomeBloc>().isOnline,
                    showBasket: true,
                    onSearchTap: () {
                      final setupBloc = context.read<InvoiceSetupBloc>();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductSearchScreen(
                            patternId: setupBloc.state.selectedPatternId,
                            invoiceSetupBloc: setupBloc,
                          ),
                        ),
                      );
                    },
                    onScanTap: () => _openBarcodeScanner(context),
                  ),
                  const SliverToBoxAdapter(child: SalesSetupBar()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
                      child: const MainCategoryDropdown(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SubCategoryListView()),
                  if (state.status == Status.loading)
                    const SliverFillRemaining(child: AppLoadingView())
                  else if (state.status == Status.failure)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppErrorView(
                        message: state.errorMessage ?? 'error'.tr(),
                      ),
                    )
                  else if (state.items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyView(
                        title: 'no_products'.tr(),
                        icon: Icons.inventory_2_outlined,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          if (index == state.items.length - 1) {
                            context.read<SalesBloc>().add(
                              const LoadMoreProducts(),
                            );
                          }
                          return ProductItemSelector(
                            product: state.items[index],
                          );
                        }, childCount: state.items.length),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.72,
                        ),
                      ),
                    ),
                  if (state.status == Status.isLoadingMore)
                    SliverToBoxAdapter(
                      child: AppLoadingView(padding: EdgeInsets.all(16.h)),
                    ),
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
