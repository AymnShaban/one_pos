import '../../../shared/presentation/widgets/report_branch_filter.dart';
import '../../branch_profit_import.dart';

class BranchSelectionSection extends StatelessWidget {
  const BranchSelectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const ReportBranchFilter(collapsible: true);
  }
}
