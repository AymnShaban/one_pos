import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/feedback/feedback.dart';
import '../../data/datasources/receipt_logo_store.dart';
import '../../data/models/receipt_template.dart';
import 'element_props_controls.dart';

class ElementLogoCard extends StatelessWidget {
  const ElementLogoCard({
    super.key,
    required this.logoPath,
    required this.useDefaultLogo,
    required this.logoHeight,
    required this.onLogoPicked,
    required this.onUseDefault,
    required this.onHeightChanged,
  });

  final String logoPath;
  final bool useDefaultLogo;
  final double logoHeight;
  final ValueChanged<String> onLogoPicked;
  final VoidCallback onUseDefault;
  final ValueChanged<double> onHeightChanged;

  Future<void> _pick(BuildContext context) async {
    final String? path;
    try {
      path = await ReceiptLogoStore().pickAndStore();
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          'receipt_designer.logo_failed'.tr(),
          type: AppSnackBarType.error,
        );
      }
      return;
    }
    if (path != null) onLogoPicked(path);
  }

  @override
  Widget build(BuildContext context) {
    final path = logoPath;
    final showsDefault = path.isEmpty && useDefaultLogo;
    return PropsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _LogoThumbnail(path: path, showsDefault: showsDefault),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(context),
                  icon: const Icon(Icons.upload_outlined),
                  label: Text('receipt_designer.upload_logo'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainAppColor,
                    side: const BorderSide(color: AppColors.mainAppColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (path.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('receipt_logo_use_default'),
                onPressed: onUseDefault,
                icon: const Icon(Icons.restore),
                label: Text('receipt_designer.use_default_logo'.tr()),
              ),
            )
          else if (showsDefault)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                'receipt_designer.default_logo_hint'.tr(),
                style: AppTextTheme.caption.copyWith(color: AppColors.grey),
              ),
            ),
          SizedBox(height: 12.h),
          PropsLabel('receipt_designer.logo_height'.tr()),
          Slider(
            min: 32,
            max: 160,
            divisions: 16,
            activeColor: AppColors.mainAppColor,
            value: logoHeight.clamp(32, 160),
            onChanged: onHeightChanged,
          ),
        ],
      ),
    );
  }
}

class _LogoThumbnail extends StatelessWidget {
  const _LogoThumbnail({required this.path, required this.showsDefault});

  final String path;
  final bool showsDefault;

  @override
  Widget build(BuildContext context) {
    final size = 56.w;
    final hasLogo = path.isNotEmpty && File(path).existsSync();
    final ImageProvider? source = hasLogo
        ? FileImage(File(path))
        : showsDefault
        ? const AssetImage(ReceiptTemplate.defaultLogoAsset)
        : null;
    final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.line),
        image: source != null
            ? DecorationImage(
                image: ResizeImage(
                  source,
                  width: cacheWidth,
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.contain,
              )
            : null,
      ),
      child: source != null
          ? null
          : Icon(Icons.image_outlined, color: AppColors.grey),
    );
  }
}
