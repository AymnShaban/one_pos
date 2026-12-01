import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../activation_key_field.dart';

class ActivationCodeStatusText extends StatelessWidget {
  const ActivationCodeStatusText({
    super.key,
    required this.state,
    this.errorMessage,
  });

  final ActivationCodeFieldState state;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final style = AppTextTheme.caption.copyWith(fontSize: 12.sp, height: 1.35);
    switch (state) {
      case ActivationCodeFieldState.error:
        return Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.errorText,
              size: 17,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                errorMessage ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(
                  color: AppColors.errorText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      case ActivationCodeFieldState.complete:
        return Row(
          children: [
            const Icon(
              Icons.check_rounded,
              color: AppColors.successText,
              size: 17,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'auth.code_complete'.tr(),
                maxLines: 1,
                style: style.copyWith(
                  color: AppColors.successText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      case ActivationCodeFieldState.normal:
        return Text(
          'auth.paste_code_hint'.tr(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: AppColors.textSubtle),
        );
    }
  }
}
