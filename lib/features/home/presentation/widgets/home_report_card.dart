part of '../../home_imports.dart';

class HomeReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final Color color;
  final VoidCallback onTap;
  final bool highlight;

  const HomeReportCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.highlight = false,
  });

  static const double textLineHeight = 1.3;
  static const double verticalPadding = 8;

  static TextStyle get titleStyle =>
      AppTextTheme.labelMedium11Bold.copyWith(height: textLineHeight);
  static TextStyle get subtitleStyle => AppTextTheme.labelMedium11.copyWith(
    color: const Color(0xff8A8F99),
    height: textLineHeight,
  );

  static double requiredHeight(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double lines(TextStyle style, int count) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(count, 'Ag').join('\n'),
          style: base.merge(style),
        ),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final h = painter.height;
      painter.dispose();
      return h;
    }

    final text = lines(titleStyle, 1) + lines(subtitleStyle, 2);
    const highlightBorder = 2 * 1.5;
    return 2 * verticalPadding + math.max(40.sp, text) + highlightBorder;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.r),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: verticalPadding,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: highlight
                ? Border.all(color: color.withValues(alpha: 0.4), width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SvgPicture.asset(icon, width: 40.sp, height: 40.sp),
                  if (highlight)
                    PositionedDirectional(
                      top: -4,
                      end: -4,
                      child: _HomeLiveBadge(color: color),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: subtitleStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeLiveBadge extends StatelessWidget {
  final Color color;

  const _HomeLiveBadge({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        'LIVE',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7.sp,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
