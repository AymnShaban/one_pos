import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';
import '../../../../../core/widgets/gradient_app_bar.dart';
import '../../data/models/customer_account_response_model.dart';
import '../widget/statement_results_widgets.dart';
import '../widget/statement_transaction_card.dart';

class ClientStatementResultsScreen extends StatefulWidget {
  final CustomerAccountStatementResponseModel statementData;
  final String clientName;
  final DateTime fromDate;
  final DateTime toDate;

  const ClientStatementResultsScreen({
    super.key,
    required this.statementData,
    required this.clientName,
    required this.fromDate,
    required this.toDate,
  });

  @override
  State<ClientStatementResultsScreen> createState() => _ClientStatementResultsScreenState();
}

class _ClientStatementResultsScreenState extends State<ClientStatementResultsScreen> {
  late List<CustomerAccountStatementItemModel> _items;
  late StatementTotals _totals;

  @override
  void initState() {
    super.initState();
    _computeTotals();
  }

  @override
  void didUpdateWidget(covariant ClientStatementResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statementData != widget.statementData) _computeTotals();
  }

  void _computeTotals() {
    _items = widget.statementData.customerAccountsReportResultDtos;
    _totals = StatementTotals.fromItems(_items);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: 'client_statement'.tr(),
        subtitle: widget.statementData.acName ?? widget.clientName,
        onBack: () => Navigator.of(context).maybePop(),
        accentIcon: Container(
          width: 34.w,
          height: 34.h,
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(Icons.account_balance, color: AppColors.whiteColor, size: 16.sp),
        ),
        actions: [
          AppBarIconButton(icon: Icons.print, onTap: () {}),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatementSummaryHeader(
                    fromDate: widget.fromDate,
                    toDate: widget.toDate,
                    count: _totals.count,
                  ),
                  StatementKpiGrid(totals: _totals),
                  SizedBox(height: 16.h),
                  StatementSectionHeader(count: _totals.count),
                  StatementBalanceCard(
                    label: 'opening_balance'.tr(),
                    amount: _totals.openingBalance,
                    accentColor: AppColors.amber,
                    backgroundColor: AppColors.amberBg,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => StatementTransactionCard(item: items[index]),
                childCount: items.length,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverToBoxAdapter(
              child: StatementBalanceCard(
                label: 'closing_balance'.tr(),
                amount: _totals.closingBalance,
                accentColor: AppColors.blue,
                backgroundColor: AppColors.blueBg,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StatementNetMovementBar(netBalance: _totals.netMovement),
    );
  }
}
