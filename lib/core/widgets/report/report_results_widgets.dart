import '../../utils/helper.dart';

class ReportInfoBar extends StatelessWidget {
  final String leading;
  final String badge;

  const ReportInfoBar({super.key, required this.leading, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 9.h),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              leading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.brandDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportListHeader extends StatelessWidget {
  final String title;
  final String trailing;

  const ReportListHeader({
    super.key,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13.sp,
            color: AppColors.brandDark,
          ),
        ),
        Text(
          trailing,
          style: TextStyle(
            fontSize: 11.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ReportDetailRow extends StatelessWidget {
  final String name;
  final String value;
  final Color? valueColor;
  final bool wrapValue;

  const ReportDetailRow({
    super.key,
    required this.name,
    required this.value,
    this.valueColor,
    this.wrapValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      textAlign: wrapValue ? TextAlign.end : null,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: valueColor,
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
          ),
          if (wrapValue) Flexible(child: valueText) else valueText,
        ],
      ),
    );
  }
}

class ReportExpandableDetails extends StatelessWidget {
  final bool isOpen;
  final List<Widget> children;

  const ReportExpandableDetails({
    super.key,
    required this.isOpen,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: isOpen
          ? Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(13.w, 8.h, 13.w, 12.h),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFBFD),
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Column(children: children),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }
}
