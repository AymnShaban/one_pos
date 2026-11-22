import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helper/helper.dart';
import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../data/models/branch_profit_response_model.dart';
import 'branch_analysis_card.dart';
import 'branch_analysis_header.dart';
import 'branch_profit_summary_card.dart';
import 'branch_profit_totals.dart';
import 'month_card.dart';

class ResultsPanel extends StatelessWidget {
  final BranchProfitResponseModel data;
  final BranchProfitTotals totals;

  const ResultsPanel({
    super.key,
    required this.data,
    required this.totals,
  });

  @override
  Widget build(BuildContext context) {
    final rows = data.rows;
    final analysisRows = data.analysisRows;
    final showAnalysis = rows.isEmpty && analysisRows.isNotEmpty;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: BranchProfitSummaryCard(totals: totals)),
        if (rows.isNotEmpty)
          SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) =>
                BranchCard(data: rows[index], index: index),
          ),
        if (showAnalysis) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: BranchAnalysisHeader(count: analysisRows.length),
            ),
          ),
          SliverList.builder(
            itemCount: analysisRows.length,
            itemBuilder: (context, index) => BranchAnalysisCard(
              row: analysisRows[index],
              isLast: index == analysisRows.length - 1,
            ),
          ),
        ],
        if (rows.isEmpty && analysisRows.isEmpty)
          SliverToBoxAdapter(
            child: AppEmptyView(
              title: 'branch_profit.no_data'.tr(),
              icon: Icons.inbox_outlined,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 40.h),
            ),
          ),
        SliverToBoxAdapter(child: SizedBox(height: 20.h)),
      ],
    );
  }
}
