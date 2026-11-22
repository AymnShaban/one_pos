part of '../../settings_imports.dart';

/// Native display name for each supported UI language. Must list every locale
/// in `EasyLocalization.supportedLocales` (French was missing before).
const Map<String, String> kLanguageNames = {
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
};

/// Current UI language's native name (falls back to the code).
String currentLanguageName(BuildContext context) =>
    kLanguageNames[context.locale.languageCode] ??
    context.locale.languageCode.toUpperCase();

/// Bottom sheet to pick the app language. Uses EasyLocalization's
/// `setLocale`, which updates the UI immediately (strings + RTL/LTR for every
/// screen, including those already in the navigation stack), persists the
/// choice, and restores it on the next launch.
Future<void> showLanguageSheet(BuildContext context) {
  final current = context.locale.languageCode;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'settings.language'.tr(),
                style: AppTextTheme.body1Bold.copyWith(
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 12.h),
              for (final entry in kLanguageNames.entries)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: _LanguageOption(
                    code: entry.key,
                    name: entry.value,
                    selected: entry.key == current,
                    onTap: () async {
                      if (entry.key != current) {
                        await context.setLocale(Locale(entry.key));
                      }
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _LanguageOption extends StatelessWidget {
  final String code;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.code,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.backgroundColor2 : AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? AppColors.mainAppColor : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('language_option_$code'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.mainAppColor
                          : AppColors.backgroundColor2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      code.toUpperCase(),
                      style: AppTextTheme.captionBold.copyWith(
                        color: selected
                            ? AppColors.whiteColor
                            : AppColors.mainAppColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      name,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.mainAppColor
                            : AppColors.textDark,
                      ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColors.mainAppColor
                        : AppColors.textMuted,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
