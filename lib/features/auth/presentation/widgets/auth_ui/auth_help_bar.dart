import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

class AuthHelpAction {
  const AuthHelpAction({required this.label, required this.onTap, this.key});

  final String label;
  final VoidCallback onTap;
  final Key? key;
}

class AuthHelpBar extends StatelessWidget {
  const AuthHelpBar({
    super.key,
    required String this.title,
    required List<AuthHelpAction> this.actions,
  }) : label = null,
       onTap = null;

  const AuthHelpBar.compact({
    super.key,
    required String this.label,
    required VoidCallback this.onTap,
  }) : title = null,
       actions = null;

  final String? title;
  final List<AuthHelpAction>? actions;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (label != null) return _compact();
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
      decoration: _surface(BorderRadius.circular(16)),
      child: Row(
        children: [
          const _HeadsetIcon(),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2Bold.copyWith(
                color: AppColors.textDark,
                fontSize: 13.sp,
                height: 1.3,
              ),
            ),
          ),
          ...actions!.map(
            (a) => Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: _ActionChip(action: a),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compact() {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: _surface(BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.headset_mic_outlined,
                color: AppColors.mainAppColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.mainAppColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static BoxDecoration _surface(BorderRadius radius) => BoxDecoration(
    color: AppColors.whiteColor,
    borderRadius: radius,
    border: Border.all(color: AppColors.line),
    boxShadow: [
      BoxShadow(
        color: AppColors.brand.withValues(alpha: 0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class _HeadsetIcon extends StatelessWidget {
  const _HeadsetIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.brandLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.headset_mic_outlined,
        color: AppColors.mainAppColor,
        size: 19,
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.action});

  final AuthHelpAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: action.key,
      color: AppColors.authFieldFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSubtle,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
