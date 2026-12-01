import '../../utils/helper.dart';
import '../gradient_app_bar.dart';

class ReportAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ReportAppBar({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.accentColor = AppColors.blue,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onBack;
  final List<Widget> actions;

  String? get _subtitle =>
      subtitle == null || subtitle!.trim().isEmpty ? null : subtitle;

  @override
  Size get preferredSize => Size.fromHeight(_subtitle == null ? 56.h : 72.h);

  @override
  Widget build(BuildContext context) {
    return GradientAppBar(
      title: title,
      subtitle: _subtitle,
      onBack: onBack ?? () => Navigator.of(context).maybePop(),
      accentIcon: AppBarAccentIcon(icon: icon, color: accentColor),
      actions: actions,
    );
  }
}
