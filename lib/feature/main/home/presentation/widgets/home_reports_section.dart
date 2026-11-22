part of '../../home_imports.dart';

class ReportsSection extends StatelessWidget {
  const ReportsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsVisibilityBloc, bool>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, showReports) {
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: HomeReportsHeader(showReports: showReports),
            ),
            if (showReports) const HomeReportsGrid(),
          ],
        );
      },
    );
  }
}

class HomeReportsGrid extends StatelessWidget {
  const HomeReportsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppResponsive.isMobile(context) ? 2 : 4;

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 4.h,
          crossAxisSpacing: 4.w,
          childAspectRatio: 2.5,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final entry = homeReportEntries[index];
            final delay = Duration(milliseconds: index * 40);
            return HomeReportCard(
              title: entry.titleKey.tr(),
              subtitle: entry.subtitleKey.tr(),
              icon: entry.icon,
              color: entry.color,
              highlight: entry.highlight,
              onTap: () => entry.open(context),
            )
                .animate()
                .fadeIn(
                  duration: 350.ms,
                  delay: delay,
                  curve: Curves.easeOut,
                )
                .slideY(
                  begin: 0.15,
                  end: 0,
                  duration: 350.ms,
                  delay: delay,
                  curve: Curves.easeOutCubic,
                );
          },
          childCount: homeReportEntries.length,
        ),
      ),
    );
  }
}

class HomeReportsHeader extends StatelessWidget {
  final bool showReports;

  const HomeReportsHeader({super.key, required this.showReports});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 8.h),
      child: HomeSectionHeader(
        title: 'home.main_reports'.tr(),
        trailing: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () => context
              .read<ReportsVisibilityBloc>()
              .add(const ToggleReportsVisibility()),
          child: Container(
            width: 36.w,
            height: 36.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: AnimatedRotation(
              turns: showReports ? 0 : 0.5,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xff8A8F99),
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
