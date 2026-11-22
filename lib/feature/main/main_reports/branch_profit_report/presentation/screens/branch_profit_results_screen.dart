import 'package:easy_localization/easy_localization.dart';
import '../../branch_profit_import.dart';
import '../widgets/branch_profit_accent_icon.dart';
import '../widgets/branch_profit_totals.dart';
import '../widgets/results_panel.dart';

class BranchProfitResultsScreen extends StatefulWidget {
  final BranchProfitResponseModel data;
  final DateTime fromDate;
  final DateTime toDate;

  const BranchProfitResultsScreen({
    super.key,
    required this.data,
    required this.fromDate,
    required this.toDate,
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
      appBar: GradientAppBar(
        // UI-005: localized (keys exist in ar/en; fr falls back).
        title: 'branch_profit.title'.tr(),
        subtitle: 'branch_profit.subtitle'.tr(),
        onBack: () => Navigator.of(context).maybePop(),
        accentIcon: const BranchProfitAccentIcon(),
      ),
      body: ResultsPanel(data: widget.data, totals: _totals),
    );
  }
}
