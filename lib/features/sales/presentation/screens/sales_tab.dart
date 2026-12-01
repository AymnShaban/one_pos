part of '../../sales_imports.dart';

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  final GlobalKey _productsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    context.read<BasketBloc>().add(const FetchBasketItems());
    context.read<SalesBranchBloc>().add(const LoadBranches());
    context.read<InvoiceSetupBloc>().add(
      const LoadInvoiceSetupData(branchId: 0),
    );
    context.read<SalesCategoryBloc>().add(const LoadSalesCategories());
  }

  Future<void> _openBarcodeScanner() => BarcodeScannerView.openWithPermission(
    context,
    onBarcodeScanned: _handleBarcodeScanned,
  );

  Future<void> _handleBarcodeScanned(String barcode) async {
    final feedback = await SalesBarcodeAdder.add(barcode);
    if (feedback == null || !mounted) return;
    showCustomSnackBar(context, feedback.message, type: feedback.type);
  }

  @override
  Widget build(BuildContext context) {
    return ProductListWrapper(
      child: BlocProvider<NewInvoiceBloc>(
        create: (_) => getIt<NewInvoiceBloc>(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final split = PosSplitLayout.isSplit(width);
            final products = KeyedSubtree(
              key: _productsKey,
              child: SalesProductsView(
                showBasket: !split,
                onScanTap: _openBarcodeScanner,
              ),
            );
            return Scaffold(
              backgroundColor: AppColors.white,
              bottomNavigationBar: split ? null : const BasketBottomBar(),
              body: split
                  ? PosSplitLayout(
                      width: width,
                      products: products,
                      basket: const BasketPanel(),
                    )
                  : products,
            );
          },
        ),
      ),
    );
  }
}
