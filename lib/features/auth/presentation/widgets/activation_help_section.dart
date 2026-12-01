import 'package:easy_localization/easy_localization.dart';

import 'package:one_pos/core/utils/helper.dart';
import '../../../support/presentation/screens/faq_screen.dart';
import '../../../support/presentation/screens/support_screen.dart';

class ActivationHelpSection extends StatelessWidget {
  const ActivationHelpSection({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.brandLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.support_agent_rounded,
                  color: AppColors.mainAppColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'auth.support_section_title'.tr(),
                      style: AppTextTheme.body2Bold.copyWith(
                        color: AppColors.textDark,
                        fontSize: 14.sp,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'auth.support_section_body'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textSubtle,
                        fontSize: 12.sp,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SupportActionButton(
                  key: const ValueKey('activation_help_support_button'),
                  icon: Icons.headset_mic_outlined,
                  label: 'auth.support_contact_cta'.tr(),
                  primary: true,
                  onTap: () => _open(context, const SupportScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SupportActionButton(
                  key: const ValueKey('activation_help_faq_button'),
                  icon: Icons.quiz_outlined,
                  label: 'auth.support_faq_cta'.tr(),
                  primary: false,
                  onTap: () => _open(context, const FaqScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupportActionButton extends StatelessWidget {
  const _SupportActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? AppColors.whiteColor : AppColors.mainAppColor;
    return Material(
      color: primary ? AppColors.mainAppColor : AppColors.brandLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: primary
            ? BorderSide.none
            : BorderSide(color: AppColors.mainAppColor.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: foreground, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      color: foreground,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
