import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/contact_channel.dart';
import 'contact_actions.dart';

class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.channel,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final ContactChannel channel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchChannel(context, channel),
      onLongPress: () => copyChannel(context, channel),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    channel.label,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      channel.display,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2Bold.copyWith(
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.north_east_rounded,
              size: 18.sp,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
