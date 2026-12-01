import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/widgets/state_views/state_views.dart';
import '../../receipts_and_payments_movement_report_import.dart';
import '../printing/vouchers_movement_actions.dart';
import '../printing/vouchers_movement_filters.dart';
import '../widgets/voucher_movement_card.dart';
import '../widgets/voucher_totals_row.dart';

class ReceiptsAndPaymentsMovementReportResultsScreen extends StatefulWidget {
  final EtMovementReportResponseModel reportData;
  final VouchersMovementFilterSnapshot? filters;
  final bool autoPrint;

  const ReceiptsAndPaymentsMovementReportResultsScreen({
    super.key,
    required this.reportData,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<ReceiptsAndPaymentsMovementReportResultsScreen> createState() =>
      _ReceiptsAndPaymentsMovementReportResultsScreenState();
}

class _ReceiptsAndPaymentsMovementReportResultsScreenState
    extends State<ReceiptsAndPaymentsMovementReportResultsScreen> {
  late String _dateRange;

  @override
  void initState() {
    super.initState();
    _dateRange = VouchersMovementFilterSnapshot.activityRange(
      widget.reportData,
    );
  }

  @override
  void didUpdateWidget(
    covariant ReceiptsAndPaymentsMovementReportResultsScreen oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) {
      _dateRange = VouchersMovementFilterSnapshot.activityRange(
        widget.reportData,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.reportData.data;
    if (items.isEmpty) {
      final message = widget.reportData.message;
      return _VouchersEmptyScaffold(
        message: message != null && message.isNotEmpty
            ? message
            : "no_data_available".tr(),
        actions: VouchersMovementActions(
          report: widget.reportData,
          filters: widget.filters,
        ),
      );
    }

    final totalReceipts = widget.reportData.totalReceipt;
    final totalPayments = widget.reportData.totalPayment;
    final net = totalReceipts - totalPayments;

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "receipts_and_payments_movement".tr(),
        subtitle: widget.filters?.period ?? _dateRange,
        icon: Icons.compare_arrows,
        actions: [
          VouchersMovementActions(
            report: widget.reportData,
            filters: widget.filters,
            autoPrint: widget.autoPrint,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReportInfoBar(
                    leading: "${items.length} ${"records".tr()}",
                    badge: _dateRange,
                  ),
                  VoucherTotalsRow(
                    totalReceipts: totalReceipts,
                    totalPayments: totalPayments,
                  ),
                  SizedBox(height: 16.h),
                  ReportListHeader(
                    title: "vouchers".tr(),
                    trailing: "${items.length} ${"of".tr()} ${items.length}",
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => VoucherMovementCard(item: items[index]),
                childCount: items.length,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ReportSummaryBar(
        label: "net_movement".tr(),
        trailing: ReportSummaryValue(
          "${net >= 0 ? '+' : ''}${formatNumber(net, decimals: 3)}",
          color: net >= 0 ? ReportNetMovementBar.positiveColor : AppColors.red,
        ),
      ),
    );
  }
}

class _VouchersEmptyScaffold extends StatelessWidget {
  final String message;
  final Widget actions;

  const _VouchersEmptyScaffold({required this.message, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "receipts_and_payments_movement".tr(),
        icon: Icons.compare_arrows,
        actions: [actions],
      ),
      body: AppEmptyView(
        title: message,
        subtitle: "no_vouchers_found".tr(),
        action: ElevatedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back, size: 18.sp),
          label: Text("back_to_filters".tr()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brand,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          ),
        ),
      ),
    );
  }
}
