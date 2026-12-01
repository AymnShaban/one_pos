import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/features/home/data/models/daily_operation_model.dart';

import '../../../../core/utils/helper.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../manager/today_bills_bloc/daily_operation_bloc.dart';
import 'home_section_card.dart';
import 'home_section_chip.dart';

class DailyOperationList extends StatelessWidget {
  const DailyOperationList({super.key});

  static const int _maxVisibleBills = 5;

  static String _today() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(now.day)}/${two(now.month)}/${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 16.h),
        decoration: HomeCardDecoration.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeSectionHeader(
              title: 'daily_operations'.tr(),
              accentColor: HomeSectionPalette.dailyAccent,
              titleColor: AppColors.textDark,
              trailing: HomeSectionChip(label: _today()),
            ),
            BlocBuilder<
              DailyOperationsBloc,
              BaseState<List<DailyOperationModel>>
            >(
              builder: (context, state) {
                if (state.status == Status.loading) {
                  return const _DailyOperationsLoading();
                }
                final bills = state.data;
                if (state.status != Status.success ||
                    bills == null ||
                    bills.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _buildBillsList(bills);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillsList(List<DailyOperationModel> bills) {
    final visibleCount = bills.length > _maxVisibleBills
        ? _maxVisibleBills
        : bills.length;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visibleCount,
      padding: EdgeInsets.only(top: 14.h),
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (context, index) => DailyOperationCard(bill: bills[index]),
    );
  }
}

class _DailyOperationsLoading extends StatelessWidget {
  const _DailyOperationsLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      margin: EdgeInsets.only(top: 14.h),
      decoration: BoxDecoration(
        color: _billBackground,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: const AppLoadingView(size: 24, color: AppColors.mainAppColor),
    );
  }
}

const Color _billBackground = Color(0xFFF5F7FE);

class DailyOperationCard extends StatelessWidget {
  final DailyOperationModel bill;

  const DailyOperationCard({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: _billBackground,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFE8EDFC),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${bill.blNo}',
              maxLines: 1,
              style: TextStyle(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w700,
                fontSize: 13.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.isArabic ? bill.patternName : bill.patternEnName,
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  _formatDate(bill.blDate),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: AppColors.greenBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              bill.finalValue,
              textDirection: ui.TextDirection.ltr,
              style: TextStyle(
                color: AppColors.successText,
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final parts = date.split('/');
      if (parts.length == 3) {
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
      return date;
    } catch (e) {
      return date;
    }
  }
}
