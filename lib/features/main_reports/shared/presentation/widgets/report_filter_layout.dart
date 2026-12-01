import 'package:one_pos/core/utils/helper.dart';

class ReportFilterSectionLabel extends StatelessWidget {
  const ReportFilterSectionLabel(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

class ReportLabeledFilter extends StatelessWidget {
  const ReportLabeledFilter({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [ReportFilterSectionLabel(label), child],
    );
  }
}

class ReportTwoColumnRow extends StatelessWidget {
  const ReportTwoColumnRow({
    super.key,
    required this.start,
    required this.end,
    this.stackBelowWidth,
    this.spacing,
  });

  final Widget start;
  final Widget end;
  final double? stackBelowWidth;
  final double? spacing;

  Widget _row(double gap) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: start),
        SizedBox(width: gap),
        Expanded(child: end),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? 12.w;
    final breakpoint = stackBelowWidth;
    if (breakpoint == null) return _row(gap);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) return _row(gap);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            start,
            SizedBox(height: gap),
            end,
          ],
        );
      },
    );
  }
}
