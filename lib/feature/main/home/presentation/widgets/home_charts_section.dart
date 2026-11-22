part of '../../home_imports.dart';

class HomeChartsSection extends StatelessWidget {
  const HomeChartsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // UI-010: the branch-distribution card showed hard-coded demo
            // percentages; it stays hidden until it is bound to real data.
            const Expanded(child: HomeWeeklySalesSection()),
          ],
        ),
      ),
    );
  }
}

class HomeChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const HomeChartCard({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xff1A1A1A),
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class HomeBranchSlice {
  final String labelKey;
  final int percent;
  final Color color;

  const HomeBranchSlice(this.labelKey, this.percent, this.color);
}

class HomeBranchDistributionCard extends StatelessWidget {
  const HomeBranchDistributionCard({super.key});

  static const List<HomeBranchSlice> _slices = [
    HomeBranchSlice('home.salmiya', 40, Color(0xff3B5BDB)),
    HomeBranchSlice('home.hawalli', 30, Color(0xff9B59B6)),
    HomeBranchSlice('home.farwaniya', 20, Color(0xff40C057)),
    HomeBranchSlice('home.ahmadi', 10, Color(0xffE67E22)),
  ];

  @override
  Widget build(BuildContext context) {
    return HomeChartCard(
      title: 'home.branches_distribution'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: SizedBox(
              height: 12.h,
              child: Row(
                children: [
                  for (final slice in _slices)
                    Expanded(
                      flex: slice.percent,
                      child: ColoredBox(color: slice.color),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
          for (final slice in _slices) HomeBranchLegendRow(slice: slice),
        ],
      ),
    );
  }
}

class HomeBranchLegendRow extends StatelessWidget {
  final HomeBranchSlice slice;

  const HomeBranchLegendRow({super.key, required this.slice});

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: 10.sp,
      color: const Color(0xff1A1A1A),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: slice.color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(child: Text(slice.labelKey.tr(), style: textStyle)),
          Text(
            '${slice.percent}%',
            style: textStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class HomeWeeklySalesData extends Equatable {
  final List<int> days;
  final List<double> ratios;

  const HomeWeeklySalesData({this.days = const [], this.ratios = const []});

  factory HomeWeeklySalesData.fromDailySales(
    List<DailySaleEntry> all,
    int today,
  ) {
    final lowerBound = today - 6;
    final window =
        all.where((e) => e.day >= lowerBound && e.day <= today).toList();
    final max = window.fold<double>(0, (m, e) => e.total > m ? e.total : m);
    return HomeWeeklySalesData(
      days: [for (final e in window) e.day],
      ratios: [for (final e in window) max == 0 ? 0.0 : e.total / max],
    );
  }

  bool get isEmpty => days.isEmpty;

  @override
  List<Object?> get props => [days, ratios];
}

class HomeWeeklySalesSection extends StatelessWidget {
  const HomeWeeklySalesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    return BlocSelector<HomeBloc, BaseState<HomeStatsModel>,
        HomeWeeklySalesData>(
      selector: (_) => HomeWeeklySalesData.fromDailySales(
        bloc.balances?.dailySales ?? const [],
        DateTime.now().day,
      ),
      builder: (context, data) => HomeWeeklySalesCard(data: data),
    );
  }
}

class HomeWeeklySalesCard extends StatelessWidget {
  final HomeWeeklySalesData data;

  const HomeWeeklySalesCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return HomeChartCard(
      title: 'home.weekly_sales'.tr(),
      child: SizedBox(
        height: 90.h,
        child: data.isEmpty
            ? const SizedBox.shrink()
            : Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < data.days.length; i++)
                    Expanded(
                      child: HomeWeeklySalesBar(
                        day: data.days[i],
                        ratio: data.ratios[i],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class HomeWeeklySalesBar extends StatelessWidget {
  final int day;
  final double ratio;

  const HomeWeeklySalesBar({super.key, required this.day, required this.ratio});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.5.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: ratio * 70.h,
            decoration: BoxDecoration(
              color: const Color(0xff3B5BDB)
                  .withValues(alpha: 0.5 + ratio * 0.5),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '$day',
            style: TextStyle(
              fontSize: 8.sp,
              color: const Color(0xff8A8F99),
            ),
          ),
        ],
      ),
    );
  }
}
