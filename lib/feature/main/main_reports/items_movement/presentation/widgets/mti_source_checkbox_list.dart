import '../../items_movement_import.dart';

class MTISourceCheckboxList extends StatelessWidget {
  const MTISourceCheckboxList({
    super.key,
    required this.sources,
    required this.selectedNames,
    required this.onToggle,
  });

  final List<MTIReportSourceModel> sources;
  final Set<String> selectedNames;
  final void Function(MTIReportSourceModel source, bool isSelected) onToggle;

  Widget _buildColumn(Iterable<MTIReportSourceModel> items) {
    return Column(
      children: [
        for (final source in items)
          MTISourceCheckboxTile(
            name: source.name,
            isSelected: selectedNames.contains(source.name),
            onTap: () => onToggle(source, selectedNames.contains(source.name)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (sources.length <= 10) return _buildColumn(sources);
    final half = (sources.length / 2).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildColumn(sources.take(half))),
        SizedBox(width: 12.w),
        Expanded(child: _buildColumn(sources.skip(half))),
      ],
    );
  }
}

class MTISourceCheckboxTile extends StatelessWidget {
  const MTISourceCheckboxTile({
    super.key,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_box : Icons.check_box_outline_blank,
              color: isSelected ? AppColors.blue : AppColors.textMuted,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isSelected ? AppColors.blue : AppColors.textDark,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
