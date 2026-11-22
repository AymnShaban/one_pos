part of '../../settings_imports.dart';

/// Compact identity card at the top of Settings, built only from the real
/// session ([UserSettingsModel]): name, role, branch, username and last login.
/// Empty fields are omitted — nothing is fabricated.
class UserProfileCard extends StatelessWidget {
  final UserSettingsModel user;
  const UserProfileCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (user.role.isNotEmpty) user.role.tr(),
      if (user.branch.isNotEmpty) user.branch,
    ].join(' · ');
    return Container(
      key: const ValueKey('settings_profile_card'),
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 14.h, 14.w, 14.h),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor2,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.mainAppColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName.isNotEmpty ? user.fullName : '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1Bold.copyWith(
                        color: AppColors.textDark,
                      ),
                    ),
                    if (meta.isNotEmpty)
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    if (user.username.isNotEmpty)
                      Text(
                        '@${user.username}',
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.mainAppColor,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (user.lastLogin.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Divider(height: 1, thickness: 1, color: AppColors.line),
            SizedBox(height: 10.h),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                SizedBox(width: 6.w),
                Text(
                  '${'settings.last_login'.tr()}: ',
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                Expanded(
                  child: Text(
                    user.lastLogin,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
