import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/helper/helper.dart';

export 'client_info_card.dart';
export 'client_picker_dialog.dart';
export 'client_statement_models.dart';

class ClientSection extends StatelessWidget {
  final int? selectedClientId;
  final String? selectedClientName;
  final Function(int, String) onClientSelected;
  final VoidCallback onShowPicker;

  const ClientSection({
    super.key,
    required this.selectedClientId,
    required this.selectedClientName,
    required this.onClientSelected,
    required this.onShowPicker,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'select_client'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 12.h),
          InkWell(
            onTap: onShowPicker,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selectedClientId != null
                      ? AppColors.blue
                      : AppColors.line,
                  width: selectedClientId != null ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8.r),
                color: selectedClientId != null
                    ? AppColors.blueBg
                    : AppColors.whiteColor,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    color: selectedClientId != null
                        ? AppColors.blue
                        : AppColors.textMuted,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      selectedClientName ?? 'choose_client'.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: selectedClientId != null
                            ? AppColors.textDark
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.textMuted,
                    size: 24.sp,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class DateRangeSection extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final Function(DateTime) onFromDateChanged;
  final Function(DateTime) onToDateChanged;
  final String? label;

  const DateRangeSection({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Expanded(
                child: _buildDatePicker(
                  label: 'from'.tr(),
                  date: fromDate,
                  onChanged: onFromDateChanged,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildDatePicker(
                  label: 'to'.tr(),
                  date: toDate,
                  onChanged: onToDateChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required Function(DateTime) onChanged,
    context
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textMuted,
          ),
        ),
        SizedBox(height: 4.h),
        InkWell(
          onTap: () async {
            final picked = await AppDatePicker.show(
              context: context,
              initialDate: date,
            );

            if (picked != null) {
              onChanged(picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: AppColors.blue,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    DateFormat('dd/MM/yyyy').format(date),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
