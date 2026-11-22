part of '../../new_invoice_imports.dart';

class NewInvoiceScreen extends StatefulWidget {
  final Map<String, dynamic>? editInvoice;
  final bool isPriceQuote;

  const NewInvoiceScreen({
    super.key,
    this.editInvoice,
    this.isPriceQuote = false,
  });

  @override
  State<NewInvoiceScreen> createState() => _NewInvoiceScreenState();
}

class _NewInvoiceScreenState extends State<NewInvoiceScreen> {
  @override
  void initState() {
    super.initState();
    final branchId = context.read<NewInvoiceBloc>().state.branchId;
    context.read<CategoryBloc>().add(LoadMainCategories(branchId: branchId));
    context.read<NewInvoiceBloc>().add(const LoadPayWays());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _NewInvoiceTopBar(
              title: widget.isPriceQuote
                  ? 'new_invoice.price_quote_title'.tr()
                  : 'new_invoice.title'.tr(),
              onBack: () => Navigator.pop(context),
            ),
            InvoiceHeaderFields(
              editInvoice:  widget.editInvoice,
              isPriceQuote: widget.isPriceQuote,
            ),
            const CategoryListView(),
            const SubCategoryListView(),
            const ProductGridView(),
            _NewInvoiceBottomBar(
              onPrevious: () => Navigator.pop(context),
              onNext: () => _onNextTapped(
                context,
                cartState: context.read<CartBloc>().state,
                invoiceState: context.read<NewInvoiceBloc>().state,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNextTapped(
      BuildContext context, {
        required CartState cartState,
        required NewInvoiceState invoiceState,
      }) {
    if (invoiceState.patternId == -1) {
      _showSnackBar(context, 'new_invoice.select_branch_and_pattern'.tr());
      return;
    }
    if (cartState.activeItems.isEmpty) {
      _showSnackBar(context, 'new_invoice.select_items'.tr());
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CartBloc>()),
            BlocProvider.value(value: context.read<NewInvoiceBloc>()),
          ],
          child: InvoiceSummaryScreen(
            editInvoice:   widget.editInvoice,
            invoiceNumber: invoiceState.lastInvoiceNumber,
            isPriceQuote:  widget.isPriceQuote,
          ),
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextTheme.caption.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        margin: EdgeInsets.all(16.w),
      ),
    );
  }
}
