import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../../domain/entities/contact_channel.dart';
import '../cubit/support_cubit.dart';
import '../cubit/support_state.dart';
import '../widgets/contact_actions.dart';
import '../widgets/support_header.dart';
import 'faq_screen.dart';

/// Self-contained: creates its own [SupportCubit] over a local
/// [SupportRepositoryImpl], so it can be pushed from anywhere (e.g. Settings)
/// without needing an ancestor `RepositoryProvider`.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupportCubit(const SupportRepositoryImpl())..load(),
      child: const _SupportView(),
    );
  }
}

class _SupportView extends StatelessWidget {
  const _SupportView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: BlocBuilder<SupportCubit, SupportState>(
        builder: (context, state) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SupportHeader(
                title: 'support.title'.tr(),
                subtitle: 'support.subtitle'.tr(),
                bottom: const _FreeSupportBadge(),
              ),
              if (state.status == SupportStatus.loading)
                Padding(
                  padding: EdgeInsets.only(top: 80.h),
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (state.status == SupportStatus.failure)
                _ErrorView(onRetry: () => context.read<SupportCubit>().load())
              else
                _Content(state: state),
            ],
          );
        },
      ),
    );
  }
}

class _FreeSupportBadge extends StatelessWidget {
  const _FreeSupportBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: AppColors.goldLight, size: 26.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'support.free_support'.tr(),
              style: AppTextTheme.body2.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final SupportState state;

  @override
  Widget build(BuildContext context) {
    final whatsapp = state.byType(ContactType.whatsapp);
    final phones = state.byType(ContactType.phone);
    final emails = state.byType(ContactType.email);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 22.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle('support.whatsapp_section'.tr()),
          Row(
            children: [
              for (int i = 0; i < whatsapp.length; i++) ...[
                if (i > 0) SizedBox(width: 12.w),
                Expanded(child: _WhatsAppButton(channel: whatsapp[i])),
              ],
            ],
          ),
          SizedBox(height: 26.h),
          _SectionTitle('support.call_section'.tr(),
              hint: 'support.copy_hint'.tr()),
          _ContactGroup(
            children: [
              for (final c in phones)
                _ContactRow(
                  icon: Icons.call_rounded,
                  color: AppColors.brand,
                  bg: AppColors.brandLight,
                  channel: c,
                ),
            ],
          ),
          SizedBox(height: 26.h),
          _SectionTitle('support.email_section'.tr()),
          _ContactGroup(
            children: [
              for (final c in emails)
                _ContactRow(
                  icon: Icons.mail_rounded,
                  color: AppColors.orange,
                  bg: AppColors.orangeBg,
                  channel: c,
                ),
            ],
          ),
          SizedBox(height: 26.h),
          const _FaqEntry(),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.hint});
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, left: 4.w, right: 4.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextTheme.titleSmall.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }
}

class _WhatsAppButton extends StatelessWidget {
  const _WhatsAppButton({required this.channel});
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
                child: Icon(Icons.chat_rounded, color: Colors.white, size: 20.sp),
              ),
              SizedBox(height: 14.h),
              Text(
                '${'support.whatsapp'.tr()} ${channel.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body1.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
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

class _ContactGroup extends StatelessWidget {
  const _ContactGroup({required this.children});
  final List<Widget> children;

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
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.color,
    required this.bg,
    required this.channel,
  });

  final IconData icon;
  final Color color;
  final Color bg;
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
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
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
            Icon(Icons.north_east_rounded,
                size: 18.sp, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _FaqEntry extends StatelessWidget {
  const _FaqEntry();

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.brandLight,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(Icons.help_outline_rounded,
                    color: Colors.white, size: 24.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'support.faq_entry_title'.tr(),
                      style: AppTextTheme.body1.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'support.faq_entry_subtitle'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        height: 1.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                size: 16.sp,
                color: AppColors.brand,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 80.h),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 44.sp, color: AppColors.textMuted),
            SizedBox(height: 12.h),
            Text(
              'support.load_error'.tr(),
              style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
            ),
            SizedBox(height: 12.h),
            FilledButton(
              onPressed: onRetry,
              child: Text('common.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
