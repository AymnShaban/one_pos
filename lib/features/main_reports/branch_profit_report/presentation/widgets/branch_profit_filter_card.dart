import '../../../../../core/utils/helper.dart';
import 'branch_expand_toggle.dart';

class BranchProfitFilterCard extends StatefulWidget {
  final String title;
  final Widget child;
  final Widget? leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;
  final bool collapsible;

  const BranchProfitFilterCard({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.actions = const [],
    this.padding,
    this.collapsible = true,
  });

  @override
  State<BranchProfitFilterCard> createState() => _BranchProfitFilterCardState();
}

class _BranchProfitFilterCardState extends State<BranchProfitFilterCard> {
  bool _isExpanded = true;

  void _toggleExpanded() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    final expanded = !widget.collapsible || _isExpanded;
    return Container(
      padding:
          widget.padding ?? EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.leading != null) ...[
                widget.leading!,
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              ...widget.actions,
              if (widget.collapsible) ...[
                SizedBox(width: 6.w),
                BranchExpandToggle(
                  isExpanded: _isExpanded,
                  onTap: _toggleExpanded,
                ),
              ],
            ],
          ),
          if (expanded) ...[SizedBox(height: 6.h), widget.child],
        ],
      ),
    );
  }
}

class BranchProfitBadge extends StatelessWidget {
  final String text;

  const BranchProfitBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: 10.sp,
          color: AppColors.blue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
