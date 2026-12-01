part of '../../../basket_imports.dart';

extension _PaymentInputSectionExt on _BasketPosSummaryState {
  Widget _buildPaymentInputSection(double remaining) {
    final isAr = context.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _payWayDropdown('new_invoice.payment_method'.tr(), isAr),
            ),
            SizedBox(width: 8.cw),
            Expanded(
              flex: 1,
              child: _labeledInput(
                'new_invoice.receipt_number'.tr(),
                (val) => _receiptNumber = val,
                '0',
              ),
            ),
            SizedBox(width: 8.cw),
            Expanded(
              flex: 1,
              child: _labeledInput(
                'new_invoice.paid'.tr(),
                (_) {},
                appCanSeePrices ? remaining.toStringAsFixed(3) : '',
                controller: _paidController,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.ch),
        ElevatedButton(
          onPressed: () {
            if (_selectedPayWay == null) {
              showCustomSnackBar(
                context,
                'new_invoice.enter_payment_method_and_amount'.tr(),
                type: AppSnackBarType.warning,
              );
              return;
            }
            final input = _paidController.text;
            final amount = FinancialRules.paymentAmount(
              input,
              remaining: remaining,
            );
            if (amount == null) {
              if (input.trim().isNotEmpty) {
                showCustomSnackBar(
                  context,
                  'new_invoice.invalid_payment_amount'.tr(),
                  type: AppSnackBarType.warning,
                );
              }
              return;
            }
            final receipt = _receiptNumber.trim().isEmpty
                ? '-'
                : _receiptNumber.trim();
            updateState(() {
              _payments.add({
                'payWay': _selectedPayWay,
                'method': _selectedPayWay!.displayName(isAr),
                'amount': amount,
                'receipt': receipt,
              });
            });
            _paidController.clear();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.mainAppColor,
            minimumSize: Size(double.infinity, 45.ch),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.cr),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: Colors.white),
              SizedBox(width: 8.cw),
              Text(
                'new_invoice.add'.tr(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _labeledInput(
    String label,
    Function(String) onChanged,
    String hint, {
    TextEditingController? controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4.ch),
        Container(
          height: 30.ch,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.cr),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            style: AppTextTheme.captionBold,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
            ),
            keyboardType: TextInputType.number,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _payWayDropdown(String label, bool isAr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4.ch),
        Container(
          height: 30.ch,
          padding: EdgeInsets.symmetric(horizontal: 8.cw),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.cr),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: BlocBuilder<PayWaysBloc, BaseState<PayWayModel>>(
            bloc: _payWaysBloc,
            builder: (context, state) {
              if (state.status == Status.loading) {
                return Center(
                  child: SizedBox(
                    width: 16.cw,
                    height: 16.cw,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              final ways = state.items;
              if (ways.isEmpty) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    state.status == Status.failure
                        ? 'common.error'.tr()
                        : 'no_results'.tr(),
                    style: AppTextTheme.caption,
                  ),
                );
              }

              if (_selectedPayWay == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _selectedPayWay == null) {
                    updateState(() => _selectedPayWay = ways.first);
                  }
                });
              }
              final selected = ways.contains(_selectedPayWay)
                  ? _selectedPayWay
                  : ways.first;

              return DropdownButtonHideUnderline(
                child: DropdownButton<PayWayModel>(
                  style: AppTextTheme.caption,
                  value: selected,
                  isExpanded: true,
                  items: ways
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            p.displayName(isAr),
                            style: AppTextTheme.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => updateState(() => _selectedPayWay = val),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
