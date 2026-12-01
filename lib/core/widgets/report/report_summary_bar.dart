import 'package:easy_localization/easy_localization.dart';

import '../../utils/helper.dart';

class ReportSummaryBar extends StatelessWidget {
  const ReportSummaryBar({
    super.key,
    required this.label,
    required this.trailing,
    this.leading,
  });

  final String label;
  final Widget trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
        decoration: const BoxDecoration(color: AppColors.textDark),
        child: Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: 8.w)],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white70, fontSize: 12.sp),
              ),
            ),
            SizedBox(width: 8.w),
            trailing,
          ],
        ),
      ),
    );
  }
}

class ReportSummaryValue extends StatelessWidget {
  const ReportSummaryValue(this.text, {super.key, this.color = Colors.white});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w700,
        fontSize: 16.sp,
      ),
    );
  }
}

class ReportNetMovementBar extends StatelessWidget {
  const ReportNetMovementBar({
    super.key,
    required this.net,
    required this.formattedNet,
  });

  static const Color positiveColor = Color(0xFF8FE3C7);

  final double net;
  final String formattedNet;

  @override
  Widget build(BuildContext context) {
    final isPositive = net >= 0;
    final color = isPositive ? positiveColor : Colors.redAccent;
    return ReportSummaryBar(
      label: 'net_movement'.tr(),
      leading: Icon(
        isPositive ? Icons.trending_up : Icons.trending_down,
        color: color,
        size: 18.sp,
      ),
      trailing: ReportSummaryValue(formattedNet, color: color),
    );
  }
}
