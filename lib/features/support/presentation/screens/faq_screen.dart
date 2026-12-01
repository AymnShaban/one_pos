import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../data/datasources/support_data_source.dart';
import '../manager/faq_bloc.dart';
import '../widgets/faq_loaded_slivers.dart';
import '../widgets/faq_search_field.dart';
import '../widgets/support_header.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          FaqBloc(const SupportDataSource())..add(const FaqLoadRequested()),
      child: const _FaqView(),
    );
  }
}

class _FaqView extends StatelessWidget {
  const _FaqView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SupportHeader(
              title: 'faq.title'.tr(),
              subtitle: 'faq.subtitle'.tr(),
              bottom: FaqSearchField(
                onChanged: (query) =>
                    context.read<FaqBloc>().add(FaqSearchChanged(query)),
              ),
            ),
          ),
          BlocSelector<FaqBloc, FaqState, FaqStatus>(
            selector: (state) => state.status,
            builder: (context, status) => switch (status) {
              FaqStatus.loading => SliverToBoxAdapter(
                child: AppLoadingView(padding: EdgeInsets.only(top: 80.h)),
              ),
              FaqStatus.failure => SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 80.h),
                  child: Center(
                    child: FilledButton(
                      onPressed: () =>
                          context.read<FaqBloc>().add(const FaqLoadRequested()),
                      child: Text('common.retry'.tr()),
                    ),
                  ),
                ),
              ),
              FaqStatus.loaded => const FaqLoadedSlivers(),
            },
          ),
        ],
      ),
    );
  }
}
