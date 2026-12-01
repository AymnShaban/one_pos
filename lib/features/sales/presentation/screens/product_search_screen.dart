part of '../../sales_imports.dart';

class ProductSearchScreen extends StatelessWidget {
  const ProductSearchScreen({
    required this.patternId,
    required this.invoiceSetupBloc,
    super.key,
  });

  final int patternId;

  final InvoiceSetupBloc invoiceSetupBloc;

  @override
  Widget build(BuildContext context) {
    return ProductListWrapper(
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: invoiceSetupBloc),
          BlocProvider(
            create: (_) => ProductSearchBloc(
              dataSource: getIt<ProductSearchDataSource>(),
              patternId: patternId,
            ),
          ),
        ],
        child: const _ProductSearchView(),
      ),
    );
  }
}

class _ProductSearchView extends StatefulWidget {
  const _ProductSearchView();

  @override
  State<_ProductSearchView> createState() => _ProductSearchViewState();
}

class _ProductSearchViewState extends State<_ProductSearchView> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<ProductSearchBloc>().add(SearchProducts(value));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: CustomTextFormField(
          controller: _controller,
          hintText: 'new_invoice.search_product'.tr(),
          prefixIcon: Icons.search,
          fillColor: Colors.transparent,
          onChanged: _onChanged,
        ),
      ),
      body: BlocBuilder<ProductSearchBloc, BaseState<ItemModel>>(
        builder: (context, state) {
          if (_controller.text.trim().isEmpty &&
              state.status == Status.initial) {
            return AppEmptyView(
              title: 'new_invoice.search_product'.tr(),
              icon: Icons.search,
            );
          }

          if (state.status == Status.loading) {
            return const AppLoadingView();
          }

          if (state.status == Status.failure) {
            return AppErrorView(message: state.errorMessage ?? 'error'.tr());
          }

          if (state.items.isEmpty) {
            return AppEmptyView(
              title: 'no_products'.tr(),
              icon: Icons.search_off_rounded,
            );
          }

          return LoadMoreListener(
            onLoadMore: () => context.read<ProductSearchBloc>().add(
              const LoadMoreSearchResults(),
            ),
            child: CustomScrollView(
              slivers: [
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
            ),
          );
        },
      ),
    );
  }
}
