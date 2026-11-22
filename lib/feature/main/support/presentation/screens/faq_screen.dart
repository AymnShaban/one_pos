import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../../domain/entities/faq_item.dart';
import '../cubit/faq_cubit.dart';
import '../cubit/faq_state.dart';
import '../widgets/contact_actions.dart';
import '../widgets/faq_tile.dart';
import '../widgets/support_header.dart';

/// Self-contained: creates its own [FaqCubit] over a local
/// [SupportRepositoryImpl], so it can be pushed from anywhere (e.g. Settings)
/// without needing an ancestor `RepositoryProvider`.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FaqCubit(const SupportRepositoryImpl())..load(),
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
      body: BlocBuilder<FaqCubit, FaqState>(
        builder: (context, state) {
          final cubit = context.read<FaqCubit>();
          final visible = state.visibleItems;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SupportHeader(
                title: 'faq.title'.tr(),
                subtitle: 'faq.subtitle'.tr(),
                bottom: _SearchField(onChanged: cubit.search),
              ),
              if (state.status == FaqStatus.loading)
                Padding(
                  padding: EdgeInsets.only(top: 80.h),
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (state.status == FaqStatus.failure)
                Padding(
                  padding: EdgeInsets.only(top: 80.h),
                  child: Center(
                    child: FilledButton(
                      onPressed: cubit.load,
                      child: Text('common.retry'.tr()),
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 32.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryChips(
                        selected: state.category,
                        onSelected: cubit.selectCategory,
                      ),
                      SizedBox(height: 16.h),
                      if (visible.isEmpty)
                        _EmptyResults(query: state.query)
                      else
                        for (final item in visible) ...[
                          FaqTile(
                            item: item,
                            expanded: state.expandedId == item.id,
                            onTap: () => cubit.toggle(item.id),
                          ),
                          SizedBox(height: 10.h),
                        ],
                      SizedBox(height: 18.h),
                      _QuoteCta(state: state),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: 'faq.search_hint'.tr(),
        hintStyle: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
        prefixIcon:
            const Icon(Icons.search_rounded, color: AppColors.textMuted),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final FaqCategory? selected;
  final ValueChanged<FaqCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Chip(
            label: 'faq.all'.tr(),
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final c in FaqCategory.values) ...[
            SizedBox(width: 8.w),
            _Chip(
              label: c.label,
              icon: c.icon,
              selected: selected == c,
              onTap: () => onSelected(selected == c ? null : c),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.brand : AppColors.card,
          borderRadius: BorderRadius.circular(999.r),
          border: Border.all(
            color: selected ? AppColors.brand : AppColors.line,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 16.sp,
                  color: selected ? Colors.white : AppColors.textMuted),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 40.sp, color: AppColors.textMuted),
          SizedBox(height: 12.h),
          Text(
            trimmed.isEmpty
                ? 'faq.empty_category'.tr()
                : 'faq.empty_results'.tr(args: [trimmed]),
            textAlign: TextAlign.center,
            style: AppTextTheme.body2Bold.copyWith(color: AppColors.textDark),
          ),
          SizedBox(height: 6.h),
          Text(
            'faq.empty_hint'.tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _QuoteCta extends StatelessWidget {
  const _QuoteCta({required this.state});
  final FaqState state;

  @override
  Widget build(BuildContext context) {
    if (state.quoteChannels.isEmpty) return const SizedBox.shrink();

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
              fontWeight: FontWeight.w800,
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
            children: [
              for (int i = 0; i < state.quoteChannels.length; i++) ...[
                if (i > 0) SizedBox(width: 10.w),
                Expanded(
                  child: _QuoteButton(
                    label: 'faq.quote'.tr(args: [state.quoteChannels[i].label]),
                    primary: i == 0,
                    onPressed: () =>
                        launchChannel(context, state.quoteChannels[i]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _QuoteButton extends StatelessWidget {
  const _QuoteButton({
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
      style: AppTextTheme.caption.copyWith(fontWeight: FontWeight.w800),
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
