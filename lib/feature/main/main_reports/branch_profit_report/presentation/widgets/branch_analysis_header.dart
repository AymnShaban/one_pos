import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helper/helper.dart';

class BranchAnalysisHeader extends StatelessWidget {
  final int count;

  const BranchAnalysisHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(14.w, 16.h, 14.w, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'branch_profit.analysis'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
              color: AppColors.navyDark,
            ),
          ),
          Text(
            '$count ${'branch_profit.items'.tr()}',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
