part of '../../../basket_imports.dart';

extension _CheckoutButtonExt on _BasketPosSummaryState {
  Widget _buildCheckoutButton({
    required double subtotal,
    required double finalValue,
    required double adjustmentAmount,
    required double remaining,
  }) {
    return BlocSelector<NewInvoiceBloc, NewInvoiceState, bool>(
      selector: (state) => state.submitStatus == Status.loading,
      builder: (context, isSubmitting) {
        return SizedBox(
          width: double.infinity,
          height: 54.ch,
          child: ElevatedButton(
            onPressed: isSubmitting
                ? null
                : () => _submitInvoice(
                    subtotal: subtotal,
                    finalValue: finalValue,
                    adjustmentAmount: adjustmentAmount,
                    remaining: remaining,
                  ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainAppColor,
              elevation: 4,
              shadowColor: AppColors.mainAppColor.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.cr),
              ),
            ),
            child: isSubmitting
                ? SizedBox(
                    width: 24.sp,
                    height: 24.sp,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.payment_rounded,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.cw),
                      Flexible(
                        child: Text(
                          'payment'.tr().toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.titleLarge.copyWith(
                            color: AppColors.white,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _submitInvoice({
    required double subtotal,
    required double finalValue,
    required double adjustmentAmount,
    required double remaining,
  }) {
    final basketState = context.read<BasketBloc>().state;
    final setupState = context.read<InvoiceSetupBloc>().state;
    final selectedBranch = context.read<SalesBranchBloc>().selectedBranch;
    final user = getIt<IUserCache>().getUserModel();

    if (basketState.items.isEmpty) {
      showCustomSnackBar(
        context,
        'cart_is_empty'.tr(),
        type: AppSnackBarType.warning,
      );
      return;
    }
    if (setupState.selectedPattern == null) {
      showCustomSnackBar(
        context,
        'Please select an invoice pattern',
        type: AppSnackBarType.warning,
      );
      return;
    }
    if (setupState.selectedCurrency == null) {
      showCustomSnackBar(
        context,
        'Please select a currency',
        type: AppSnackBarType.warning,
      );
      return;
    }
    if (user == null) {
      showCustomSnackBar(
        context,
        'User not authenticated',
        type: AppSnackBarType.error,
      );
      return;
    }
    final totalPaid = _payments.fold<double>(
      0,
      (sum, p) => sum + (p['amount'] as double),
    );
    switch (BasketCheckout.validate(
      branchId: selectedBranch?.branchId,
      finalValue: finalValue,
      totalPaid: totalPaid,
      hasCustomer: _selectedAccount != null,
    )) {
      case CheckoutBlocker.noBranch:
        showCustomSnackBar(
          context,
          'checkout.select_branch'.tr(),
          type: AppSnackBarType.warning,
        );
        return;
      case CheckoutBlocker.negativeTotal:
        showCustomSnackBar(
          context,
          'common.error'.tr(),
          type: AppSnackBarType.error,
        );
        return;
      case CheckoutBlocker.unpaidWithoutCustomer:
        showCustomSnackBar(
          context,
          'checkout.customer_required_for_credit'.tr(),
          type: AppSnackBarType.warning,
        );
        return;
      case null:
        break;
    }

    final items = BasketCheckout.buildItems(basketState.items);

    final payWays = _payments.map((p) {
      final payWay = p['payWay'] as PayWayModel?;
      final method = p['method'] as String? ?? '';
      return PayReceiptModel(
        payingValue: p['amount'] as double,
        payingType: payWay?.code ?? 0,
        receiptNumber: p['receipt'] as String? ?? '-',
        payWayName: payWay?.arName.isNotEmpty == true ? payWay!.arName : method,
        payWayEnName: payWay?.enName.isNotEmpty == true
            ? payWay!.enName
            : method,
      );
    }).toList();

    final request = CreateInvoiceRequest(
      invoicePatternId: setupState.selectedPattern!.patternId,
      invoiceDate: DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now()),
      companyBranchId: selectedBranch!.branchId,
      remainder: remaining,
      currencyId: setupState.selectedCurrency!.currencyId,
      currencyRate: setupState.selectedCurrency!.rate,
      customerId: _selectedAccount?.accountId,
      totalValue: subtotal,
      totalDiscount: _isDiscountAddition ? 0 : adjustmentAmount,
      totalAddition: _isDiscountAddition ? adjustmentAmount : 0,
      finalValue: finalValue,
      payingType: payWays.isNotEmpty ? payWays.first.payingType : 0,
      createdBy: user.fullUserName,
      items: items,
      payWays: payWays,
    );

    context.read<NewInvoiceBloc>().add(SubmitInvoice(request));
  }
}
