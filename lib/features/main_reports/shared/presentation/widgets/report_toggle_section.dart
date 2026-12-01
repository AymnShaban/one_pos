import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/filters/filter_widgets.dart';

class ReportToggleSection extends StatelessWidget {
  const ReportToggleSection({
    super.key,
    required this.title,
    required this.options,
    this.enabled = true,
  });

  final String title;
  final List<ToggleOption> options;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterSectionLabel(title: title),
        SizedBox(height: 8.h),
        ToggleCard(
          options: options
              .map(
                (option) => ToggleOption(
                  title: option.title,
                  subtitle: option.subtitle,
                  value: option.value,
                  onChanged: (value) {
                    if (enabled) option.onChanged(value);
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
