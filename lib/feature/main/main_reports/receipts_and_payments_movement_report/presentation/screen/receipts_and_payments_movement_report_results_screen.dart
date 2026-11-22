import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../../invoices_profit/presentation/widget/report_results_widgets.dart';
import '../../receipts_and_payments_movement_report_import.dart';
import '../widget/voucher_movement_card.dart';
import '../widget/voucher_totals_row.dart';

class ReceiptsAndPaymentsMovementReportResultsScreen extends StatefulWidget {
  final EtMovementReportResponseModel reportData;

  const ReceiptsAndPaymentsMovementReportResultsScreen({
    super.key,
    required this.reportData,
  });

  @override
  State<ReceiptsAndPaymentsMovementReportResultsScreen> createState() =>
      _ReceiptsAndPaymentsMovementReportResultsScreenState();
}

class _ReceiptsAndPaymentsMovementReportResultsScreenState
    extends State<ReceiptsAndPaymentsMovementReportResultsScreen> {
  DateTime? _firstDate;
  DateTime? _lastDate;

  @override
  void initState() {
    super.initState();
    for (final item in widget.reportData.data) {
      final d = item.etDate;
      if (_firstDate == null || d.isBefore(_firstDate!)) _firstDate = d;
      if (_lastDate == null || d.isAfter(_lastDate!)) _lastDate = d;
    }
  }

  String _dateRange() {
    if (_firstDate == null || _lastDate == null) return '';
    final format = DateFormat('dd-MM-yyyy');
    return "${format.format(_firstDate!)} - ${format.format(_lastDate!)}";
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
      );
    }

    final totalReceipts = widget.reportData.totalReceipt;
    final totalPayments = widget.reportData.totalPayment;
    final net = totalReceipts - totalPayments;
    final dateRange = _dateRange();

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: "receipts_and_payments_movement".tr(),
        subtitle: dateRange,
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppBarIconButton(icon: Icons.print, onTap: () {}),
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
                    badge: dateRange,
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
        trailing: Text(
          "${net >= 0 ? '+' : ''}${formatNumber(net, decimals: 3)}",
          style: TextStyle(
            color: net >= 0 ? const Color(0xFF8FE3C7) : AppColors.red,
            fontWeight: FontWeight.w800,
            fontSize: 15.sp,
          ),
        ),
      ),
    );
  }
}

class _VouchersEmptyScaffold extends StatelessWidget {
  final String message;

  const _VouchersEmptyScaffold({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: "receipts_and_payments_movement".tr(),
        onBack: () => Navigator.of(context).maybePop(),
        actions: [
          AppBarIconButton(icon: Icons.print, onTap: () {}),
        ],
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
