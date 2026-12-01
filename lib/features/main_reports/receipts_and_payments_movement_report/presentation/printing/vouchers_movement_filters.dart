import 'package:easy_localization/easy_localization.dart';

import '../../../../document_printing/document_printing_imports.dart'
    show DocumentDates, DocumentFilterEntry;
import '../../../invoices_profit/presentation/manager/employees/bloc/employees_bloc.dart';
import '../../../invoices_profit/presentation/manager/employees/bloc/employees_state.dart';
import '../../../shared/branches/presentation/manager/bloc/branches_bloc.dart';
import '../../receipts_and_payments_movement_report_import.dart';

class VouchersMovementFilterSnapshot {
  const VouchersMovementFilterSnapshot({
    required this.fromDate,
    required this.toDate,
    this.entries = const [],
  });

  final DateTime fromDate;

  final DateTime toDate;

  final List<DocumentFilterEntry> entries;

  String get period => DocumentDates.range(fromDate, toDate);

  static String activityRange(EtMovementReportResponseModel report) {
    final dates = report.activityDates;
    return dates == null ? '' : DocumentDates.range(dates.first, dates.last);
  }

  static VouchersMovementFilterSnapshot capture(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
    required String exchangeRate,
    required bool showPosted,
    required bool showUnposted,
    required bool showNetVoucher,
    required bool repByClient,
    required int sortIndex,
  }) {
    final isAr = context.isArabic;
    final costCenter = context.read<CostCentersBloc>().state.selectedCostCenter;
    final source = context.read<ReportSourceBloc>().state.selectedReportSource;
    String yesNo(bool v) => (v ? 'yes' : 'no').tr();
    DocumentFilterEntry entry(String key, String? value) =>
        DocumentFilterEntry(label: key.tr(), value: value ?? '');
    return VouchersMovementFilterSnapshot(
      fromDate: fromDate,
      toDate: toDate,
      entries: DocumentFilterEntry.compact([
        entry(
          'branch',
          context.read<BranchesBloc>().state.selectedBranch?.braName,
        ),
        entry(
          'cost_center',
          isAr ? costCenter?.codeAndArabicName : costCenter?.codeAndEnglishName,
        ),
        entry(
          'rep',
          context.read<EmployeesBloc>().state.selectedEmployee?.empName,
        ),
        entry(
          'received_from',
          context.read<ReceivedFromBloc>().state.selectedItem,
        ),
        entry(
          'delivered_to',
          context.read<DeliveredToBloc>().state.selectedItem,
        ),
        entry('report_source', isAr ? source?.name : source?.eName),
        entry('exchange_rate', exchangeRate == '1' ? null : exchangeRate),
        entry('show_posted', yesNo(showPosted)),
        entry('show_unposted', yesNo(showUnposted)),
        entry('show_net_voucher', yesNo(showNetVoucher)),
        entry('rep_by_client', yesNo(repByClient)),
        entry(
          'order_by',
          (sortIndex == 1 ? 'by_voucher_number' : 'by_date').tr(),
        ),
      ]),
    );
  }
}
