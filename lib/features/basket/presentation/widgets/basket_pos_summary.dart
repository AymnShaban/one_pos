part of '../../basket_imports.dart';

class BasketPosSummary extends StatefulWidget {
  const BasketPosSummary({super.key});

  @override
  State<BasketPosSummary> createState() => _BasketPosSummaryState();
}

class _BasketPosSummaryState extends State<BasketPosSummary> {
  double _discountPercent = 0.0;
  bool _isDiscountAddition = false;
  String _receiptNumber = '';
  PayWayModel? _selectedPayWay;
  CustomerAccountModel? _selectedAccount;
  final List<Map<String, dynamic>> _payments = [];

  late final PayWaysBloc _payWaysBloc;
  final TextEditingController _paidController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _payWaysBloc = getIt<PayWaysBloc>()..add(const FetchPayWays());
  }

  @override
  void dispose() {
    _payWaysBloc.close();
    _paidController.dispose();
    super.dispose();
  }

  Future<void> _openCustomerSearch() async {
    final result = await showDialog<CustomerAccountModel>(
      context: context,
      builder: (_) => const CustomerSearchDialog(),
    );
    if (result != null) {
      updateState(() => _selectedAccount = result);
    }
  }

  void updateState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BasketBloc, BaseState<ItemModel>, List<ItemModel>>(
      selector: (state) => state.items,
      builder: (context, items) {
        if (items.isEmpty) return const SizedBox.shrink();

        final totals = BasketTotals.compute(
          items: items,
          adjustmentPercent: _discountPercent,
          isAddition: _isDiscountAddition,
          payments: _payments,
        );
        final totalAmount = totals.subtotal;
        final discountAmount = totals.adjustmentAmount;
        final netAmount = totals.netAmount;
        final totalPaid = totals.totalPaid;
        final remainingAmount = totals.remaining;

        return Column(
          children: [
            Container(
              margin: EdgeInsets.all(12.cw),
              padding: EdgeInsets.all(16.cw),
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppColors.codGray
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12.cr),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAccountSearch(),
                  SizedBox(height: 4.ch),
                  _buildTotalsSection(totalAmount, netAmount, discountAmount),
                  SizedBox(height: 8.ch),
                  _buildQuantitySection(totals.totalQuantity, totals.itemCount),
                  SizedBox(height: 16.ch),
                  _buildPaymentInputSection(remainingAmount),
                  if (_payments.isNotEmpty) ...[
                    SizedBox(height: 16.ch),
                    _buildPaymentsTable(),
                  ],
                  SizedBox(height: 16.ch),
                  _buildBalanceSummary(totalPaid, remainingAmount),
                ],
              ),
            ),
            SizedBox(height: 8.ch),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.cw),
              child: _buildCheckoutButton(
                subtotal: totalAmount,
                finalValue: netAmount,
                adjustmentAmount: discountAmount,
                remaining: remainingAmount,
              ),
            ),
          ],
        );
      },
    );
  }
}
