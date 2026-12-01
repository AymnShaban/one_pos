import 'package:easy_localization/easy_localization.dart';
import '../../utils/helper.dart';

class RemovableChipsRow extends StatelessWidget {
  final List<String> items;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;

  const RemovableChipsRow({
    super.key,
    required this.items,
    required this.onRemove,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        ...List.generate(
          items.length,
          (i) => InputChip(
            label: Text(
              items[i],
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.brandDark,
              ),
            ),
            backgroundColor: AppColors.brandLight,
            onDeleted: () => onRemove(i),
          ),
        ),
        ActionChip(
          label: Text(
            '+ ${'filters.add_chip'.tr()}',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.brandDark,
            ),
          ),
          backgroundColor: AppColors.brandLight,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
