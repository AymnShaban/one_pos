import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';
import '../../../shared/presentation/widgets/report_select_all_button.dart';
import '../../data/models/branch_profit_options.dart';
import 'branch_profit_filter_card.dart';

class OptionsSection extends StatelessWidget {
  final BranchProfitOptions options;
  final ValueChanged<BranchProfitOptions> onChanged;

  const OptionsSection({
    super.key,
    required this.options,
    required this.onChanged,
  });

  static const double _twoColumnWidth = 360;

  Widget _tile(OptionData option) {
    return BranchProfitOptionTile(
      option: option,
      onChanged: (value) => onChanged(options.updateOption(option.key, value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final optionsList = options.getOptions();
    final allSelected = options.allSelected;
    return BranchProfitFilterCard(
      title: 'options'.tr(),
      actions: [
        ReportSelectAllButton(
          allSelected: allSelected,
          onTap: () => onChanged(options.toggleAll(!allSelected)),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _twoColumnWidth) {
            return Column(children: optionsList.map(_tile).toList());
          }
          final half = (optionsList.length / 2).ceil();
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: optionsList.take(half).map(_tile).toList(),
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Column(
                  children: optionsList.skip(half).map(_tile).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class BranchProfitOptionTile extends StatelessWidget {
  final OptionData option;
  final ValueChanged<bool> onChanged;

  const BranchProfitOptionTile({
    super.key,
    required this.option,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = option.value;
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Material(
        type: MaterialType.transparency,
        child: CheckboxListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
          dense: true,
          visualDensity: VisualDensity.compact,
          title: Text(
            option.label.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? AppColors.blue : AppColors.textDark,
            ),
          ),
          value: isSelected,
          onChanged: (value) => onChanged(value ?? false),
          activeColor: AppColors.blue,
          checkColor: AppColors.white,
          controlAffinity: ListTileControlAffinity.leading,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          tileColor: Colors.transparent,
          selected: isSelected,
          selectedTileColor: Colors.transparent,
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.blue.withValues(alpha: 0.1)
                : null,
          ),
        ),
      ),
    );
  }
}
