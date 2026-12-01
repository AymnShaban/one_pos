import 'package:easy_localization/easy_localization.dart';
import '../../receipts_and_payments_movement_report_import.dart';

class ReceiptsAndPaymentsMovementReportAdvancedFiltersScreen
    extends StatefulWidget {
  final int initialSelectedCount;

  const ReceiptsAndPaymentsMovementReportAdvancedFiltersScreen({
    super.key,
    required this.initialSelectedCount,
  });

  @override
  State<ReceiptsAndPaymentsMovementReportAdvancedFiltersScreen> createState() =>
      _ReceiptsAndPaymentsMovementReportAdvancedFiltersScreenState();
}

class _ReceiptsAndPaymentsMovementReportAdvancedFiltersScreenState
    extends State<ReceiptsAndPaymentsMovementReportAdvancedFiltersScreen> {
  bool showReceipts = true;
  bool showPayments = true;
  bool showNetVoucher = true;
  bool showPosted = true;
  bool showUnposted = true;
  bool repByClient = true;
  int sortIndex = 0;

  void _close() =>
      Navigator.of(context).pop<Map<String, dynamic>>(_getResult());

  Map<String, dynamic> _getResult() {
    return {
      'selectedSourceIds': <int>[
        if (showReceipts) ...[1, 2],
        if (showPayments) ...[3, 4],
      ],
      'showReceipts': showReceipts,
      'showPayments': showPayments,
      'showNetVoucher': showNetVoucher,
      'showPosted': showPosted,
      'showUnposted': showUnposted,
      'repByClient': repByClient,
      'sortIndex': sortIndex,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "advanced_filter".tr(),
        subtitle: "display_options_order".tr(),
        icon: Icons.compare_arrows,
        onBack: _close,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilterSectionLabel(title: "display_options".tr()),
            ToggleCard(
              options: [
                ToggleOption(
                  title: "receipt_vouchers".tr(),
                  value: showReceipts,
                  onChanged: (v) => setState(() => showReceipts = v),
                ),
                ToggleOption(
                  title: "payment_vouchers".tr(),
                  value: showPayments,
                  onChanged: (v) => setState(() => showPayments = v),
                ),
                ToggleOption(
                  title: "show_net_voucher".tr(),
                  value: showNetVoucher,
                  onChanged: (v) => setState(() => showNetVoucher = v),
                ),
                ToggleOption(
                  title: "show_posted".tr(),
                  value: showPosted,
                  onChanged: (v) => setState(() => showPosted = v),
                ),
                ToggleOption(
                  title: "show_unposted".tr(),
                  value: showUnposted,
                  onChanged: (v) => setState(() => showUnposted = v),
                ),
                ToggleOption(
                  title: "rep_by_client".tr(),
                  value: repByClient,
                  onChanged: (v) => setState(() => repByClient = v),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            FilterSectionLabel(title: "order_by".tr()),
            SegmentedFilter(
              options: ["by_date".tr(), "by_voucher_number".tr()],
              selectedIndex: sortIndex,
              onChanged: (i) => setState(() => sortIndex = i),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FilterBottomBar(
        primaryLabel: "apply".tr(),
        secondaryLabel: "back".tr(),
        onSecondary: _close,
        onPrimary: _close,
      ),
    );
  }
}
