part of '../../settings_imports.dart';

class SettingsAppFooter extends StatelessWidget {
  final String version;
  const SettingsAppFooter({super.key, required this.version});

  static const String productName = 'TheOne POS';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            image: const DecorationImage(
              image: AssetImage(AppAssets.appLogo),
              fit: BoxFit.contain,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.line),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          productName,
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.textDark),
        ),
        Text(
          version,
          textDirection: TextDirection.ltr,
          style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(height: 4.h),
        Text(
          'settings.copyright'.tr(),
          style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
