import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';
import 'result_card_parts.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.result});

  final StatsResult result;

  @override
  Widget build(BuildContext context) {
    return ResultCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultCardTitle(result: result, subtitle: result.subtitle),
          ...result.emphasizedItems.map((g) => StatsHeadlineValue(item: g)),
          ResultStatRows(items: result.regularItems),
        ],
      ),
    );
  }
}

class StatsHeadlineValue extends StatelessWidget {
  const StatsHeadlineValue({super.key, required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 0, 14.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ChatUi.tr(item.labelKey),
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
          ChatUi.ltr(
            item.value,
            AppTextTheme.titleSmallBold.copyWith(
              color: item.tone == ResultTone.danger
                  ? AppColors.red
                  : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
