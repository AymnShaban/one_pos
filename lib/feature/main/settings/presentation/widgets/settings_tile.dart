part of '../../settings_imports.dart';

/// One settings row: 36×36 rounded icon tile | title (+ optional one-line
/// muted subtitle) | trailing (value, switch, badge, or a direction-aware
/// chevron for tappable rows). Min height 56, full-row ripple.
///
/// [destructive] rows (logout / reset) use [AppColors.red] for the icon tile
/// and title. [iconColor] is kept for source compatibility; the default look
/// uses the app's primary color on [AppColors.backgroundColor2].
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  const SettingsTile({
    super.key,
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? AppColors.red : AppColors.mainAppColor;
    final tileBg = destructive ? AppColors.redBg : AppColors.backgroundColor2;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        color: destructive ? AppColors.red : AppColors.textDark,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textMuted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 8.w),
                trailing!,
              ] else if (onTap != null)
                // chevron_right_rounded has matchTextDirection → mirrors in RTL.
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small value badge used as a tile trailing (e.g. the current language).
class SettingsValueBadge extends StatelessWidget {
  final String text;
  const SettingsValueBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor2,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            text,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.mainAppColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 22),
      ],
    );
  }
}
