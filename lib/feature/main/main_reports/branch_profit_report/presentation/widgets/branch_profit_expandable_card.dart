import '../../../../../../core/helper/helper.dart';

class BranchProfitExpandableCard extends StatefulWidget {
  final EdgeInsetsGeometry margin;
  final BoxBorder? border;
  final Widget? leading;
  final String title;
  final TextStyle titleStyle;
  final String? subtitle;
  final String amount;
  final Color amountColor;
  final List<Widget> stats;
  final WidgetBuilder detailBuilder;

  const BranchProfitExpandableCard({
    super.key,
    required this.margin,
    this.border,
    this.leading,
    required this.title,
    required this.titleStyle,
    this.subtitle,
    required this.amount,
    required this.amountColor,
    required this.stats,
    required this.detailBuilder,
  });

  @override
  State<BranchProfitExpandableCard> createState() =>
      _BranchProfitExpandableCardState();
}

class _BranchProfitExpandableCardState
    extends State<BranchProfitExpandableCard> {
  bool _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: widget.border,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: _toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
              child: Row(
                children: [
                  if (widget.leading != null) widget.leading!,
                  Expanded(child: _buildTitle()),
                  Text(
                    widget.amount,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: widget.amountColor,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20.sp,
                      color: _expanded ? AppColors.gold : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(15.w, 0, 15.w, 13.h),
            child: Row(
              children: [
                for (var i = 0; i < widget.stats.length; i++) ...[
                  if (i > 0) SizedBox(width: 8.w),
                  widget.stats[i],
                ],
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: AlignmentDirectional.topCenter,
            child: _expanded
                ? widget.detailBuilder(context)
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: widget.titleStyle),
        if (widget.subtitle != null) ...[
          SizedBox(height: 2.h),
          Text(
            widget.subtitle!,
            style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}
