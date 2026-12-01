import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_colors.dart';

class AnalysisSwitchOption {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const AnalysisSwitchOption({
    required this.title,
    required this.value,
    required this.onChanged,
  });
}

class AnalysisSwitchOptionsCard extends StatelessWidget {
  final List<AnalysisSwitchOption> options;

  const AnalysisSwitchOptionsCard({super.key, required this.options});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: options
            .map((option) => AnalysisSwitchTile(option: option))
            .toList(),
      ),
    );
  }
}

class AnalysisSwitchTile extends StatelessWidget {
  final AnalysisSwitchOption option;

  const AnalysisSwitchTile({super.key, required this.option});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              option.title,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textDark),
            ),
          ),
          Switch(
            value: option.value,
            onChanged: option.onChanged,
            activeThumbColor: AppColors.blue,
            activeTrackColor: AppColors.blue.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}
