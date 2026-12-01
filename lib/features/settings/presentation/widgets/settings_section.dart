part of '../../settings_imports.dart';

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;

  const SettingsSection({super.key, required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: 6.w, bottom: 8.h),
          child: Text(
            title,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: AppColors.textDark.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                ...tiles.indexed.expand(
                  (entry) => [
                    if (entry.$1 > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 64,
                        color: AppColors.line,
                      ),
                    entry.$2,
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
