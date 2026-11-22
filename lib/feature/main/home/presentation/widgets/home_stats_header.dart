part of '../../home_imports.dart';

class HomeStatsHeaderSection extends StatelessWidget {
  const HomeStatsHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, BaseState<HomeStatsModel>, HomeStatsModel>(
      selector: (state) =>
          state.items.isEmpty ? const HomeStatsModel() : state.items.first,
      builder: (context, stats) => HomeStatsHeader(stats: stats),
    );
  }
}

class HomeStatsHeader extends StatelessWidget {
  final HomeStatsModel stats;

  const HomeStatsHeader({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final unit = 'home.riyal_sa'.tr();

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.backgroundImage),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 12.h,
        left: 16.w,
        right: 16.w,
        bottom: 8.h,
      ),
      child: Column(
        children: [
          SizedBox(height: 80.h),
          Row(
            children: [
              Expanded(
                child: HomeStatCard(
                  label: 'home.sales_total'.tr(),
                  value: stats.totalRevenue,
                  unit: unit,
                  icon: Icons.attach_money_rounded,
                  accent: const Color(0xff40C057),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: HomeStatCard(
                  label: 'home.costs'.tr(),
                  value: stats.totalExpenses,
                  unit: unit,
                  icon: Icons.remove_circle_outline_rounded,
                  accent: const Color(0xffE74C3C),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: HomeStatCard(
                  label: 'home.daily_sales'.tr(),
                  value: stats.todaySales,
                  unit: unit,
                  icon: Icons.show_chart_rounded,
                  accent: const Color(0xff3B5BDB),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomeStatCard extends StatelessWidget {
  final String label;
  final num value;
  final String unit;
  final IconData icon;
  final Color accent;

  const HomeStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.accent,
  });

  static String formatMoney(num value) {
    final str = value.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      buf.write(str[i]);
      final remaining = str.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buf.write(',');
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: 120,
          padding: EdgeInsets.fromLTRB(10.w, 16.h, 10.w, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption
                    .copyWith(color: const Color(0xff8A8F99)),
              ),
              Text(
                formatMoney(value),
                style: AppTextTheme.titleSmallBold,
              ),
            ],
          ),
        ),
        Positioned(
          top: -14.h,
          child: CircleAvatar(
            radius: 17.w,
            backgroundColor: AppColors.white,
            child: Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 20.sp),
            ),
          ),
        ),
      ],
    );
  }
}
