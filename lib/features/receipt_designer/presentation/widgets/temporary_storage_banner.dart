import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class TemporaryStorageBanner extends StatelessWidget {
  const TemporaryStorageBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.amberBg,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'receipt_designer.temporary_storage'.tr(),
                style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
