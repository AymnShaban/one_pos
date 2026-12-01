import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';
import 'result_card_parts.dart';
import 'table_card.dart';

class EntityCard extends StatelessWidget {
  const EntityCard({super.key, required this.result});

  final EntityResult result;

  @override
  Widget build(BuildContext context) {
    final table = result.table;
    return ResultCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntityCardHeader(result: result),
          ResultStatRows(items: result.fields),
          if (table != null) ...[
            const ResultDivider(),
            ResultCardTitle(result: table),
            ResultTableBody(result: table, maxRows: 6),
            ResultStatRows(items: table.footer),
          ],
        ],
      ),
    );
  }
}

class EntityCardHeader extends StatelessWidget {
  const EntityCardHeader({super.key, required this.result});

  final EntityResult result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 12.w, 8.h),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.backgroundColor2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              ChatUi.icon(result.icon),
              size: 20,
              color: AppColors.mainAppColor,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ChatUi.tr(result.titleKey, result.titleArgs),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                ChatUi.ltr(
                  result.heading,
                  AppTextTheme.body2Bold.copyWith(color: AppColors.textDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({super.key, required this.result});

  final EmptyResult result;

  @override
  Widget build(BuildContext context) => ResultCardFrame(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    child: Row(
      children: [
        const Icon(Icons.inbox_outlined, color: AppColors.textMuted, size: 22),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            ChatUi.tr(result.messageKey),
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    ),
  );
}
