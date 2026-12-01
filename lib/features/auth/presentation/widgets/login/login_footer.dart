import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../support/presentation/screens/support_screen.dart';
import '../auth_ui/auth_ui.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthHelpBar.compact(
          label: 'auth.contact_support_cta'.tr(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
          ),
        ),
        const SizedBox(height: 14),
        AppVersionText(
          prefix: 'The One Ai',
          style: AppTextTheme.caption.copyWith(
            color: AppColors.textSubtle,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }
}
