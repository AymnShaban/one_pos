import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/contact_channel.dart';
import 'contact_actions.dart';

class FaqQuoteCta extends StatelessWidget {
  const FaqQuoteCta({super.key, required this.channels});

  final List<ContactChannel> channels;

  @override
  Widget build(BuildContext context) {
    if (channels.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: AppColors.navyGradient,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'faq.cta_title'.tr(),
            style: AppTextTheme.titleMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'faq.cta_subtitle'.tr(),
            style: AppTextTheme.body2.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
              height: 1.5,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: List.generate(
              channels.length,
              (i) => Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: i > 0 ? 10.w : 0),
                  child: FaqQuoteButton(
                    label: 'faq.quote'.tr(args: [channels[i].label]),
                    primary: i == 0,
                    onPressed: () => launchChannel(context, channels[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FaqQuoteButton extends StatelessWidget {
  const FaqQuoteButton({
    super.key,
    required this.label,
    required this.primary,
    required this.onPressed,
  });

  final String label;
  final bool primary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.caption.copyWith(fontWeight: FontWeight.w700),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
    );
    if (primary) {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navyDark,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: shape,
        ),
        onPressed: onPressed,
        child: text,
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        shape: shape,
      ),
      onPressed: onPressed,
      child: text,
    );
  }
}
