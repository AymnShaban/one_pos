part of '../../new_invoice_imports.dart';

class InvoiceDetailsScreen extends StatelessWidget {
  final int invoiceId;
  final int invoiceNo;

  const InvoiceDetailsScreen({
    super.key,
    required this.invoiceId,
    required this.invoiceNo,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InvoiceDetailsBloc>(),
      child: _InvoiceDetailsView(invoiceNo: invoiceNo, invoiceId: invoiceId),
    );
  }
}

class _InvoiceDetailsView extends StatefulWidget {
  final int invoiceNo;
  final int invoiceId;

  const _InvoiceDetailsView({required this.invoiceNo,required this.invoiceId});

  @override
  State<_InvoiceDetailsView> createState() => _InvoiceDetailsViewState();
}

class _InvoiceDetailsViewState extends State<_InvoiceDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<InvoiceDetailsBloc>().add(LoadInvoiceDetails(invoiceId: widget.invoiceId, invoiceNo: widget.invoiceNo));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.mainAppColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'invoice_details.title'.tr(),
          style: AppTextTheme.titleSmallBold.copyWith(color: Colors.white),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () {
                final invoice =
                    context.read<InvoiceDetailsBloc>().state.data;
                if (invoice == null) return;
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                  ),
                  builder: (_) => BlocProvider(
                    create: (_) => getIt<PrinterBloc>(),
                    child: PrintReceiptSheet(invoice: invoice),
                  ),
                );
              },
              icon: const Icon(Icons.print_outlined, color: Colors.white),
            ),
          ),
          // Share the invoice PDF (same document as print — saved designer
          // layout and paper size).
          Builder(
            builder: (buttonContext) => IconButton(
              key: const ValueKey('invoice_details_share'),
              onPressed: () {
                final invoice =
                    buttonContext.read<InvoiceDetailsBloc>().state.data;
                if (invoice == null) return;
                InvoicePdfActions.share(
                  buttonContext,
                  invoice,
                  origin: InvoicePdfActions.originOf(buttonContext),
                );
              },
              icon: const Icon(Icons.share_outlined, color: Colors.white),
            ),
          ),
        ],
      ),
      body: BlocBuilder<InvoiceDetailsBloc, BaseState<InvoiceDetailsModel>>(
        builder: (context, state) {
          if (state.status == Status.loading || state.status == Status.initial) {
            return const AppLoadingView();
          }
          if (state.status == Status.failure || state.data == null) {
            return AppErrorView(
              retryLabel: 'common.retry'.tr(),
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<InvoiceDetailsBloc>().add(
                    LoadInvoiceDetails(
                      invoiceId: state.data?.invoiceId ?? widget.invoiceId,
                      invoiceNo: widget.invoiceNo,
                    ),
                  ),
            );
          }
          return _InvoiceBody(invoice: state.data!);
        },
      ),
    );
  }
}

class _InvoiceBody extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _InvoiceBody({required this.invoice});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderCard(invoice: invoice),
          SizedBox(height: 8.h),
          _CustomerCard(invoice: invoice),
          SizedBox(height: 8.h),
          _ItemsSection(invoice: invoice),
          SizedBox(height: 8.h),
          _PaymentsSection(invoice: invoice),
          if (invoice.discounts.isNotEmpty) ...[
            SizedBox(height: 8.h),
            _DiscountsSection(invoice: invoice),
          ],
          SizedBox(height: 8.h),
          _TotalsCard(invoice: invoice),
          SizedBox(height: 8.h),
          _FooterBar(invoice: invoice),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
