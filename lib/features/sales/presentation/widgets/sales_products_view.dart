part of '../../sales_imports.dart';

class SalesProductsView extends StatelessWidget {
  final bool showBasket;
  final VoidCallback onScanTap;

  const SalesProductsView({
    super.key,
    required this.showBasket,
    required this.onScanTap,
  });

  void _openSearch(BuildContext context) {
    final setupBloc = context.read<InvoiceSetupBloc>();
    GuardedNavigation.push<void>(
      context,
      ProductSearchScreen,
      MaterialPageRoute(
        builder: (_) => ProductSearchScreen(
          patternId: setupBloc.state.selectedPatternId,
          invoiceSetupBloc: setupBloc,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final salesBloc = context.read<SalesBloc>();
    return SalesTabListeners(
      child: LoadMoreListener(
        onLoadMore: () => salesBloc.add(const LoadMoreProducts()),
        child: BlocBuilder<SalesBloc, BaseState<ItemModel>>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.items != curr.items ||
              prev.errorMessage != curr.errorMessage ||
              prev.metadata[SalesBloc.staleSinceKey] !=
                  curr.metadata[SalesBloc.staleSinceKey],
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                HomeAppBar(
                  showBasket: showBasket,
                  onSearchTap: () => _openSearch(context),
                  onScanTap: onScanTap,
                ),
                const SliverToBoxAdapter(child: SalesSetupBar()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
                    child: const MainCategoryDropdown(),
                  ),
                ),
                const SliverToBoxAdapter(child: SubCategoryListView()),
                if (state.metadata[SalesBloc.staleSinceKey]
                    case final DateTime since)
                  SliverToBoxAdapter(child: StaleProductsBanner(since: since)),
                if (state.status == Status.loading)
                  const SliverFillRemaining(child: AppLoadingView())
                else if (state.status == Status.failure)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorView(
                      message: state.errorMessage ?? 'error'.tr(),
                      retryLabel: 'common.retry'.tr(),
                      onRetry: () =>
                          context.read<SalesBloc>().add(const ReloadProducts()),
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
                  ProductGridSliver(
                    items: state.items,
                    itemBuilder: (context, index) =>
                        ProductItemSelector(product: state.items[index]),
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
    );
  }
}
