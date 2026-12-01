import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../data/datasources/support_data_source.dart';
import '../manager/support_bloc.dart';
import '../widgets/free_support_badge.dart';
import '../widgets/support_content.dart';
import '../widgets/support_header.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SupportBloc(const SupportDataSource())
            ..add(const SupportLoadRequested()),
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SupportHeader(
              title: 'support.title'.tr(),
              subtitle: 'support.subtitle'.tr(),
              bottom: const FreeSupportBadge(),
            ),
          ),
          const SliverToBoxAdapter(child: _SupportBody()),
        ],
      ),
    );
  }
}

class _SupportBody extends StatelessWidget {
  const _SupportBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupportBloc, SupportState>(
      builder: (context, state) => switch (state.status) {
        SupportStatus.loading => AppLoadingView(
          padding: EdgeInsets.only(top: 80.h),
        ),
        SupportStatus.failure => AppErrorView(
          message: 'support.load_error'.tr(),
          icon: Icons.cloud_off_rounded,
          retryLabel: 'common.retry'.tr(),
          padding: EdgeInsets.only(top: 80.h),
          onRetry: () =>
              context.read<SupportBloc>().add(const SupportLoadRequested()),
        ),
        SupportStatus.loaded => SupportContent(channels: state.channels),
      },
    );
  }
}
