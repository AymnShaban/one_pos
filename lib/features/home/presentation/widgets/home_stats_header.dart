part of '../../home_imports.dart';

class HomeStatsHeaderSection extends StatelessWidget {
  const HomeStatsHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, BaseState<HomeStatsModel>, HomeStatsModel>(
      selector: (state) =>
          state.items.isEmpty ? const HomeStatsModel() : state.items.first,
      builder: (context, stats) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemUi.onBrand,
        child: HomeStatsHeader(stats: stats),
      ),
    );
  }
}

class HomeStatsHeader extends StatelessWidget {
  final HomeStatsModel stats;

  const HomeStatsHeader({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.backgroundImage),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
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
                  icon: Icons.attach_money_rounded,
                  accent: const Color(0xff40C057),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: HomeStatCard(
                  label: 'home.costs'.tr(),
                  value: stats.totalExpenses,
                  icon: Icons.remove_circle_outline_rounded,
                  accent: const Color(0xffE74C3C),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: HomeStatCard(
                  label: 'home.daily_sales'.tr(),
                  value: stats.todaySales,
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
  final IconData icon;
  final Color accent;

  const HomeStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  static String formatMoney(num value, {int decimals = 3}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final dot = fixed.indexOf('.');
    final whole = dot < 0 ? fixed : fixed.substring(0, dot);
    final fraction = dot < 0 ? '' : fixed.substring(dot);
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final negative = value < 0 && double.parse(fixed) != 0;
    return '${negative ? '-' : ''}$grouped$fraction';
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
                style: AppTextTheme.caption.copyWith(
                  color: const Color(0xff8A8F99),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatMoney(value),
                  maxLines: 1,
                  style: AppTextTheme.titleSmallBold,
                ),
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
