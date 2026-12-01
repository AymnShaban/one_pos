import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

import 'report_filter_layout.dart';

class ReportToggleOption {
  const ReportToggleOption({
    required this.titleKey,
    required this.value,
    required this.onChanged,
  });

  final String titleKey;
  final bool value;
  final ValueChanged<bool> onChanged;
}

class ReportToggleOptionsCard extends StatelessWidget {
  const ReportToggleOptionsCard({super.key, required this.options});

  final List<ReportToggleOption> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportFilterSectionLabel('options'.tr()),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: options
                .map(
                  (option) => ReportToggleRow(
                    title: option.titleKey.tr(),
                    value: option.value,
                    onChanged: option.onChanged,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class ReportToggleRow extends StatelessWidget {
  const ReportToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13.sp, color: AppColors.textDark),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.blue,
            inactiveTrackColor: AppColors.line,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
