part of '../../home_imports.dart';

class HomeCollapsibleList extends StatefulWidget {
  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final int maxVisible;
  final Color? accentColor;
  final String chipLabel;
  final Color chipBackground;
  final Color chipForeground;
  final Widget? footer;

  const HomeCollapsibleList({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    required this.chipLabel,
    this.maxVisible = 5,
    this.accentColor,
    this.chipBackground = HomeSectionPalette.chipBg,
    this.chipForeground = AppColors.textMuted,
    this.footer,
  });

  @override
  State<HomeCollapsibleList> createState() => _HomeCollapsibleListState();
}

class _HomeCollapsibleListState extends State<HomeCollapsibleList> {
  bool _expanded = true;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final visibleCount = _expanded
        ? math.min(widget.itemCount, widget.maxVisible)
        : 0;
    const divider = Divider(
      height: 1,
      thickness: 1,
      color: HomeSectionPalette.divider,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 14.h),
      decoration: HomeCardDecoration.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeSectionHeader(
            title: widget.title,
            accentColor: widget.accentColor ?? AppColors.mainAppColor,
            titleColor: AppColors.textDark,
            trailing: HomeSectionChip(
              label: widget.chipLabel,
              background: widget.chipBackground,
              foreground: widget.chipForeground,
              onTap: widget.itemCount > 0 ? _toggle : null,
            ),
          ),
          SizedBox(height: 6.h),
          if (visibleCount > 0)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleCount,
              padding: EdgeInsets.zero,
              separatorBuilder: (_, _) => divider,
              itemBuilder: widget.itemBuilder,
            ),
          if (visibleCount > 0 && widget.footer != null) ...[
            divider,
            SizedBox(height: 14.h),
            widget.footer!,
          ],
        ],
      ),
    );
  }
}
