import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/contact_channel.dart';
import 'contact_row.dart';

class ContactGroup extends StatelessWidget {
  const ContactGroup({
    super.key,
    required this.channels,
    required this.icon,
    required this.color,
    required this.background,
  });

  final List<ContactChannel> channels;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: List.generate(
          channels.length,
          (i) => Column(
            children: [
              if (i > 0) const Divider(height: 1, color: AppColors.line),
              ContactRow(
                icon: icon,
                color: color,
                background: background,
                channel: channels[i],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
