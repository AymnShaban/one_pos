part of '../../settings_imports.dart';

class SettingsBody extends StatelessWidget {
  final UserSettingsModel user;
  const SettingsBody({super.key, required this.user});

  static const double maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: 20.h);
    final items = <Widget>[
      Text(
        'settings.title'.tr(),
        style: AppTextTheme.heading2.copyWith(color: AppColors.textDark),
      ),
      SizedBox(height: 2.h),
      Text(
        'settings.subtitle'.tr(),
        style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
      ),
      SizedBox(height: 16.h),

      UserProfileCard(user: user),
      gap,

      SettingsSection(
        title: 'settings.account'.tr(),
        tiles: [
          SettingsTile(
            icon: Icons.person_outline_rounded,
            title: 'settings.username'.tr(),
            subtitle: user.username.isNotEmpty ? user.username : '—',
          ),
          SettingsTile(
            icon: Icons.badge_outlined,
            title: 'settings.role'.tr(),
            subtitle: user.role.isNotEmpty ? user.role.tr() : '—',
          ),
          SettingsTile(
            icon: Icons.storefront_outlined,
            title: 'settings.branch'.tr(),
            subtitle: user.branch.isNotEmpty ? user.branch : '—',
          ),
        ],
      ),
      gap,

      SettingsSection(
        title: 'settings.preferences'.tr(),
        tiles: [
          SettingsTile(
            key: const ValueKey('settings_language_tile'),
            icon: Icons.language_rounded,
            title: 'settings.language'.tr(),
            subtitle: 'settings.language_subtitle'.tr(),
            trailing: SettingsValueBadge(text: currentLanguageName(context)),
            onTap: () => showLanguageSheet(context),
          ),
        ],
      ),
      gap,

      SettingsSection(
        title: 'settings.printing'.tr(),
        tiles: [
          SettingsTile(
            icon: Icons.receipt_long_outlined,
            title: 'settings.receipt_designer'.tr(),
            subtitle: 'settings.receipt_designer_subtitle'.tr(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrintSettingsScreen()),
            ),
          ),
          SettingsTile(
            key: const ValueKey('settings_document_printing_tile'),
            icon: Icons.print_outlined,
            title: 'document_printing.settings_title'.tr(),
            subtitle: 'document_printing.settings_subtitle'.tr(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DocumentPrintSettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      gap,

      SettingsSection(
        title: 'settings.application'.tr(),
        tiles: [
          SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'settings.app_version'.tr(),
            trailing: Text(
              _versionText(),
              textDirection: TextDirection.ltr,
              style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
            ),
          ),
          SettingsTile(
            icon: Icons.quiz_outlined,
            title: 'settings.faq'.tr(),
            subtitle: 'settings.faq_subtitle'.tr(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FaqScreen()),
            ),
          ),
          SettingsTile(
            icon: Icons.support_agent_rounded,
            title: 'settings.support'.tr(),
            subtitle: 'settings.support_subtitle'.tr(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SupportScreen()),
            ),
          ),
        ],
      ),
      gap,

      SettingsSection(
        title: 'settings.session'.tr(),
        tiles: [
          SettingsTile(
            key: const ValueKey('settings_reset_activation_tile'),
            icon: Icons.restart_alt_rounded,
            title: 'settings.reset_activation'.tr(),
            subtitle: 'settings.reset_activation_subtitle'.tr(),
            destructive: true,
            onTap: () => confirmSettingsResetActivation(context),
          ),
          SettingsTile(
            key: const ValueKey('settings_logout_tile'),
            icon: Icons.logout_rounded,
            title: 'settings.logout'.tr(),
            destructive: true,
            onTap: () => confirmSettingsLogout(context),
          ),
        ],
      ),
      SizedBox(height: 24.h),

      SettingsAppFooter(version: _versionText()),
    ];
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView.builder(
          key: const ValueKey('settings_list'),
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 16.h, 16.w, 32.h),
          itemCount: items.length,
          itemBuilder: (_, index) => items[index],
        ),
      ),
    );
  }

  String _versionText() {
    if (user.appVersion.isEmpty) return 'settings.version_unavailable'.tr();
    return user.buildNumber.isNotEmpty
        ? '${user.appVersion} (${user.buildNumber})'
        : user.appVersion;
  }
}
