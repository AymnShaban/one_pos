import 'package:easy_localization/easy_localization.dart';
import '../../branch_profit_import.dart';
import '../widgets/branch_profit_totals.dart';
import '../widgets/results_panel.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/branch_profit_print_job.dart';

class BranchProfitResultsScreen extends StatefulWidget {
  final BranchProfitResponseModel data;
  final DateTime fromDate;
  final DateTime toDate;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const BranchProfitResultsScreen({
    super.key,
    required this.data,
    required this.fromDate,
    required this.toDate,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<BranchProfitResultsScreen> createState() =>
      _BranchProfitResultsScreenState();
}

class _BranchProfitResultsScreenState extends State<BranchProfitResultsScreen> {
  late BranchProfitTotals _totals;

  @override
  void initState() {
    super.initState();
    _totals = BranchProfitTotals.fromData(widget.data);
  }

  @override
  void didUpdateWidget(covariant BranchProfitResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _totals = BranchProfitTotals.fromData(widget.data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: 'branch_profit.title'.tr(),
        subtitle: 'branch_profit.subtitle'.tr(),
        icon: Icons.account_balance_wallet,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => BranchProfitPrintJob.build(
              ReportPrintHelpers.context(c),
              report: widget.data,
              filters:
                  widget.filters ??
                  DocumentReportFilters(
                    fromDate: widget.fromDate,
                    toDate: widget.toDate,
                  ),
            ),
          ),
        ],
      ),
      body: ResultsPanel(data: widget.data, totals: _totals),
    );
  }
}
