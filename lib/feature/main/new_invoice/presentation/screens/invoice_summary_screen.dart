part of '../../new_invoice_imports.dart';

class InvoiceSummaryScreen extends StatefulWidget {
  final Map<String, dynamic>? editInvoice;
  final int invoiceNumber;
  final bool isPriceQuote;

  const InvoiceSummaryScreen({
    super.key,
    this.editInvoice,
    required this.invoiceNumber,
    this.isPriceQuote = false,
  });

  @override
  State<InvoiceSummaryScreen> createState() => _InvoiceSummaryScreenState();
}

class _InvoiceSummaryScreenState extends State<InvoiceSummaryScreen> {
  final _discountPercentController  = TextEditingController(text: '0');
  final _additionPercentController  = TextEditingController(text: '0');
  final _paidController             = TextEditingController();
  final _receiptNumberController    = TextEditingController();

  PaymentWayModel? _selectedPayWay;
  bool _isAdditionMode = false;

  @override
  void dispose() {
    _discountPercentController.dispose();
    _additionPercentController.dispose();
    _paidController.dispose();
    _receiptNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: _InvoiceSummaryAppBar(invoiceNumber: widget.invoiceNumber),
      body: BlocListener<NewInvoiceBloc, NewInvoiceState>(
        listenWhen: (prev, curr) =>
        prev.submitStatus != curr.submitStatus,
        listener: (context, state) {
          if (state.submitStatus == Status.success) {
            showCustomSnackBar(
                context, 'new_invoice.order_saved_successfully'.tr());
            context.read<CartBloc>().add(const ClearCart());
            Navigator.popUntil(context, (r) => r.isFirst);
          }
          if (state.submitStatus == Status.failure) {
            showCustomSnackBar(
                context, state.errorMessage ?? 'common.error'.tr());
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CartItemsTable(
                    items: cartState.items,
                    onPriceEdit: (i, p) => context
                        .read<CartBloc>()
                        .add(UpdateItemPrice(index: i, newPrice: p)),
                    onDiscountEdit: (i, d) => context
                        .read<CartBloc>()
                        .add(UpdateItemDiscount(index: i, discount: d)),
                    onNoteEdit: (i, n) => context
                        .read<CartBloc>()
                        .add(UpdateItemNote(index: i, note: n)),
                    onRemove: (productId) => context
                        .read<CartBloc>()
                        .add(RemoveItemFromCart(productId)),
                  ),
                  SizedBox(height: 16.h),
                  _CustomerRow(editInvoice: widget.editInvoice),
                  SizedBox(height: 16.h),
                  _TotalsSection(
                    cartState:                 cartState,
                    isAdditionMode:            _isAdditionMode,
                    discountPercentController: _discountPercentController,
                    additionPercentController: _additionPercentController,
                    onToggleMode: (val) {
                      setState(() {
                        _isAdditionMode = val;
                        _discountPercentController.text = '0';
                        _additionPercentController.text = '0';
                      });
                      context.read<CartBloc>().add(
                        val
                            ? const UpdateAdditionPercent(0)
                            : const UpdateDiscountPercent(0),
                      );
                    },
                    onDiscountChanged: (p) => context
                        .read<CartBloc>()
                        .add(UpdateDiscountPercent(p)),
                    onAdditionChanged: (p) => context
                        .read<CartBloc>()
                        .add(UpdateAdditionPercent(p)),
                  ),
                  SizedBox(height: 16.h),
                  _SummaryFields(cartState: cartState),
                  SizedBox(height: 16.h),
                  PaymentSection(
                    payWays: context
                        .read<NewInvoiceBloc>()
                        .state
                        .payWaysState
                        .items,
                    selectedPayWay:    _selectedPayWay,
                    paidController:    _paidController,
                    receiptController: _receiptNumberController,
                    receipts:          cartState.receipts,
                    totalDue:          cartState.totalAfterAdjustments,
                    onPayWayChanged: (pw) {
                      setState(() => _selectedPayWay = pw);
                      if (pw != null && pw.isCash) {
                        _paidController.text = cartState
                            .totalAfterAdjustments
                            .toStringAsFixed(2);
                      } else {
                        _paidController.clear();
                      }
                    },
                    onAddReceipt: () {
                      if (_selectedPayWay == null ||
                          _paidController.text.isEmpty) {
                        showCustomSnackBar(
                          context,
                          'new_invoice.enter_payment_method_and_amount'.tr(),
                        );
                        return;
                      }
                      context.read<CartBloc>().add(
                        AddPayReceipt(
                          PayReceiptModel(
                            payingValue:   double.parse(_paidController.text),
                            payingType:    _selectedPayWay!.code,
                            receiptNumber: _receiptNumberController.text,
                            payWayName:    _selectedPayWay!.nameAr,
                            payWayEnName:  _selectedPayWay!.nameEn,
                          ),
                        ),
                      );
                      _paidController.clear();
                      _receiptNumberController.clear();
                    },
                    onRemoveReceipt: (i) => context
                        .read<CartBloc>()
                        .add(RemovePayReceipt(i)),
                  ),
                  SizedBox(height: 24.h),
                  _SubmitButton(
                    isEdit:      widget.editInvoice != null,
                    hasReceipts: cartState.receipts.isNotEmpty,
                    onTap: () => _submit(context, cartState),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _submit(BuildContext context, CartState cartState) {
    if (cartState.receipts.isEmpty) return;

    final invoiceBloc = context.read<NewInvoiceBloc>();
    final state       = invoiceBloc.state;

    if (widget.editInvoice != null) {
      invoiceBloc.add(
        EditInvoice(
          EditInvoiceRequest(
            invoiceId:       widget.editInvoice!['InvoiceID'],
            invoiceNo:       widget.editInvoice!['InvoiceNo'].toString(),
            invoiceDate:     widget.editInvoice!['InvoiceDate'],
            companyBranchId: state.branchId == 0
                ? widget.editInvoice!['CompanyBranchID']
                : state.branchId,
            payingType:      widget.editInvoice!['PayingType'],
            remainder:       cartState.remaining,
            currencyId:      state.currencyId,
            currencyRate:    state.currencyRate,
            customerId:      widget.editInvoice!['CustomerID'],
            totalValue:      cartState.subtotal,
            totalDiscount:   cartState.discountAmount,
            totalAddition:   cartState.additionAmount,
            finalValue:      cartState.totalAfterAdjustments,
            items:           cartState.items,
            payWays:         cartState.receipts,
          ),
        ),
      );
    } else {
      invoiceBloc.add(
        SubmitInvoice(
          CreateInvoiceRequest(
            invoicePatternId: state.patternId,
            invoiceDate: DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now()),
            companyBranchId:  state.branchId,
            remainder:        cartState.remaining,
            currencyId:       state.currencyId,
            currencyRate:     state.currencyRate,
            totalValue:       cartState.subtotal,
            totalDiscount:    cartState.discountAmount,
            totalAddition:    cartState.additionAmount,
            finalValue:       cartState.totalAfterAdjustments,
            payingType:       cartState.receipts.first.payingType,
            items:            cartState.items,
            payWays:          cartState.receipts,
          ),
        ),
      );
    }
  }
}
