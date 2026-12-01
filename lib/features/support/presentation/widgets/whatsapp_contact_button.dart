import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/contact_channel.dart';
import 'contact_actions.dart';

class WhatsAppContactButton extends StatelessWidget {
  const WhatsAppContactButton({super.key, required this.channel});

  final ContactChannel channel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () => launchChannel(
          context,
          channel,
          message: 'support.whatsapp_greeting'.tr(),
        ),
        onLongPress: () => copyChannel(context, channel),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                '${'support.whatsapp'.tr()} ${channel.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body1.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4.h),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  channel.display,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
