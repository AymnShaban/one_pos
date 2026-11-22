part of '../../settings_imports.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadSettings());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: BlocConsumer<SettingsBloc, BaseState<UserSettingsModel>>(
          listener: (context, state) {
            // Logout navigation is owned by SessionManager (confirm button +
            // SettingsBloc._onLogout) — no 'logout' branch here. Reset
            // activation is a SEPARATE operation and navigates to Activation.
            if (state.metadata['action'] == 'reset_activation') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (context) {
                      final bloc = getIt<ActivationBloc>();
                      bloc.initDevice(context);
                      return bloc;
                    },
                    child: const ActivationScreen(),
                  ),
                ),
              );
              showCustomSnackBar(
                context,
                'settings.reset_success'.tr(),
                type: AppSnackBarType.success,
              );
            }
            if (state.status == Status.failure &&
                state.metadata['action'] == 'reset_activation_failed') {
              showCustomSnackBar(
                context,
                state.errorMessage ?? 'common.error'.tr(),
                type: AppSnackBarType.error,
              );
            }
          },
          builder: (context, state) {
            if (state.status == Status.loading && state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == Status.failure && state.items.isEmpty) {
              return _SettingsError(
                onRetry: () =>
                    context.read<SettingsBloc>().add(const LoadSettings()),
              );
            }
            final user = state.items.isNotEmpty
                ? state.items.first
                : const UserSettingsModel();
            return _SettingsBody(user: user);
          },
        ),
      ),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  final UserSettingsModel user;
  const _SettingsBody({required this.user});

  /// Content width cap on tablets; phones use the full width.
  static const double maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: 20.h);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          key: const ValueKey('settings_list'),
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 16.h, 16.w, 32.h),
          children: [
            // ── Header ──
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

            // ── Identity (real session data only) ──
            UserProfileCard(user: user),
            gap,

            // ── Account (display-only, real session data) ──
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

            // ── Preferences: language ──
            SettingsSection(
              title: 'settings.preferences'.tr(),
              tiles: [
                SettingsTile(
                  key: const ValueKey('settings_language_tile'),
                  icon: Icons.language_rounded,
                  title: 'settings.language'.tr(),
                  subtitle: 'settings.language_subtitle'.tr(),
                  trailing: SettingsValueBadge(
                    text: currentLanguageName(context),
                  ),
                  onTap: () => showLanguageSheet(context),
                ),
              ],
            ),
            gap,

            // ── Printing ──
            SettingsSection(
              title: 'settings.printing'.tr(),
              tiles: [
                SettingsTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'settings.receipt_designer'.tr(),
                  subtitle: 'settings.receipt_designer_subtitle'.tr(),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrintSettingsScreen(),
                    ),
                  ),
                ),
              ],
            ),
            gap,

            // ── Application ──
            SettingsSection(
              title: 'settings.application'.tr(),
              tiles: [
                SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'settings.app_version'.tr(),
                  trailing: Text(
                    _versionText(),
                    textDirection: TextDirection.ltr,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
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

            // ── Session (dangerous actions in red) ──
            SettingsSection(
              title: 'settings.session'.tr(),
              tiles: [
                SettingsTile(
                  key: const ValueKey('settings_reset_activation_tile'),
                  icon: Icons.restart_alt_rounded,
                  title: 'settings.reset_activation'.tr(),
                  subtitle: 'settings.reset_activation_subtitle'.tr(),
                  destructive: true,
                  onTap: () => _confirmResetActivation(context),
                ),
                SettingsTile(
                  key: const ValueKey('settings_logout_tile'),
                  icon: Icons.logout_rounded,
                  title: 'settings.logout'.tr(),
                  destructive: true,
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            _AppFooter(version: _versionText()),
          ],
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

class _SettingsError extends StatelessWidget {
  final VoidCallback onRetry;
  const _SettingsError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.red,
            ),
            SizedBox(height: 12.h),
            Text(
              'settings.load_error'.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
            ),
            SizedBox(height: 16.h),
            FilledButton(onPressed: onRetry, child: Text('common.retry'.tr())),
          ],
        ),
      ),
    );
  }
}

/// App identity + version. "TheOne POS" is the product (brand) name, not
/// translatable UI copy.
class _AppFooter extends StatelessWidget {
  final String version;
  const _AppFooter({required this.version});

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
            image: DecorationImage(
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

// ── Logout → the ONE centralized SessionManager.logout() (Phase-02) ──
Future<void> _confirmLogout(BuildContext context) async {
  final ok = await AppDialog.confirm(
    context,
    title: 'common.logout_confirmation'.tr(),
    icon: Icons.logout_rounded,
    destructive: true,
  );
  // Does NOT deactivate the device.
  if (ok) getIt<SessionManager>().logout();
}

// ── Device reset / deactivation — SEPARATE from logout. ──
Future<void> _confirmResetActivation(BuildContext context) async {
  final bloc = context.read<SettingsBloc>();
  final ok = await AppDialog.confirm(
    context,
    title: 'settings.reset_activation_title'.tr(),
    message: 'settings.reset_activation_message'.tr(),
    confirmLabel: 'settings.reset'.tr(),
    icon: Icons.restart_alt_rounded,
    destructive: true,
  );
  if (ok) bloc.add(const ResetActivationRequested());
}
