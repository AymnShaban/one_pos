import 'package:flutter/services.dart';

import '../theme/app_system_ui.dart';
import '../utils/helper.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? accentIcon;

  const GradientAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.accentIcon,
  });

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 56.h : 72.h);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.onBrand,
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 14.h),
            child: Row(
              children: [
                if (onBack != null)
                  _CircleIconButton(
                    icon: Icons.arrow_back_ios_new,
                    onTap: onBack!,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                  )
                else
                  SizedBox(width: 34.w),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: _FitHeight(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                          if (subtitle != null)
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (accentIcon != null) accentIcon! else SizedBox(width: 34.w),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppBarAccentIcon extends StatelessWidget {
  const AppBarAccentIcon({
    super.key,
    required this.icon,
    this.color = AppColors.blue,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(icon, color: Colors.white, size: 16.sp),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? background;
  final String? tooltip;
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.background,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.h,
        decoration: BoxDecoration(
          color: background ?? Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: Colors.white, size: 16.sp),
      ),
    );
    if (tooltip == null) return button;
    return Semantics(button: true, label: tooltip, child: button);
  }
}

class AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? background;
  const AppBarIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 6.w),
      child: _CircleIconButton(
        icon: icon,
        onTap: onTap,
        background: background,
      ),
    );
  }
}

class _FitHeight extends StatelessWidget {
  const _FitHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: constraints.maxWidth, child: child),
      ),
    );
  }
}
