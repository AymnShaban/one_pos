import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/contact_channel.dart';
import 'contact_group.dart';
import 'faq_entry_card.dart';
import 'support_section_title.dart';
import 'whatsapp_contact_button.dart';

class SupportContent extends StatelessWidget {
  const SupportContent({super.key, required this.channels});

  final List<ContactChannel> channels;

  List<ContactChannel> _byType(ContactType type) =>
      channels.where((c) => c.type == type).toList();

  @override
  Widget build(BuildContext context) {
    final whatsapp = _byType(ContactType.whatsapp);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 22.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SupportSectionTitle(text: 'support.whatsapp_section'.tr()),
          Row(
            children: List.generate(
              whatsapp.length,
              (i) => Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: i > 0 ? 12.w : 0),
                  child: WhatsAppContactButton(channel: whatsapp[i]),
                ),
              ),
            ),
          ),
          SizedBox(height: 26.h),
          SupportSectionTitle(
            text: 'support.call_section'.tr(),
            hint: 'support.copy_hint'.tr(),
          ),
          ContactGroup(
            channels: _byType(ContactType.phone),
            icon: Icons.call_rounded,
            color: AppColors.brand,
            background: AppColors.brandLight,
          ),
          SizedBox(height: 26.h),
          SupportSectionTitle(text: 'support.email_section'.tr()),
          ContactGroup(
            channels: _byType(ContactType.email),
            icon: Icons.mail_rounded,
            color: AppColors.orange,
            background: AppColors.orangeBg,
          ),
          SizedBox(height: 26.h),
          const FaqEntryCard(),
          SizedBox(height: 28.h),
          Center(
            child: Text(
              'support.company_blurb'.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.textMuted,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
