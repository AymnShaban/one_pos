part of '../../home_imports.dart';

class HomeWeeklySalesSection extends StatelessWidget {
  const HomeWeeklySalesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    return BlocSelector<
      HomeBloc,
      BaseState<HomeStatsModel>,
      HomeWeeklySalesData
    >(
      selector: (_) => HomeWeeklySalesData.fromDailySales(
        bloc.balances?.dailySales ?? const [],
        DateTime.now(),
      ),
      builder: (context, data) => HomeWeeklySalesCard(data: data),
    );
  }
}

abstract final class HomeWeeklySalesPalette {
  static const Color bar = Color(0xff5B7CF5);
  static const Color today = Color(0xff3B5BDB);
  static const Color peakTop = Color(0xff3B5BDB);
  static const Color peakBottom = Color(0xff1E3A8A);
  static const Color empty = Color(0xffDCE3F7);
  static const Color label = Color(0xff8A8F99);
  static const Color selectedSlot = Color(0xffEEF2FF);

  static const LinearGradient peak = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [peakTop, peakBottom],
  );
}

abstract final class HomeWeeklySalesFormat {
  static String _locale(BuildContext context) => context.locale.languageCode;

  static String range(BuildContext context, DateTime start, DateTime end) {
    final locale = _locale(context);
    final startPattern = start.year == end.year ? 'd MMM' : 'd MMM y';
    return '${DateFormat(startPattern, locale).format(start)} – '
        '${DateFormat('d MMM y', locale).format(end)}';
  }

  static String weekdayShort(DateTime date) =>
      'home.weekday_${date.weekday}'.tr();

  static String weekdayFull(BuildContext context, DateTime date) =>
      DateFormat('EEEE', _locale(context)).format(date);

  static String fullDate(BuildContext context, DateTime date) =>
      DateFormat('d MMMM y', _locale(context)).format(date);

  static String compactAmount(BuildContext context, double total) =>
      NumberFormat.compact(locale: _locale(context)).format(total);
}

class HomeWeeklySalesCard extends StatefulWidget {
  final HomeWeeklySalesData data;

  const HomeWeeklySalesCard({super.key, required this.data});

  @override
  State<HomeWeeklySalesCard> createState() => _HomeWeeklySalesCardState();
}

class _HomeWeeklySalesCardState extends State<HomeWeeklySalesCard> {
  DateTime? _selectedDate;

  int get _selectedIndex {
    final days = widget.data.days;
    final index = days.indexWhere((d) => d.date == _selectedDate);
    return index == -1 ? days.length - 1 : index;
  }

  void _select(HomeWeeklySalesDay day) {
    if (day.date == _selectedDate) return;
    setState(() => _selectedDate = day.date);
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.data.days;
    return HomeSectionCard(
      header: HomeSectionHeader(
        title: 'home.weekly_sales'.tr(),
        accentColor: HomeWeeklySalesPalette.today,
      ),
      child: days.isEmpty
          ? SizedBox(height: 90.h)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HomeSectionChip(
                    label: HomeWeeklySalesFormat.range(
                      context,
                      days.first.date,
                      days.last.date,
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                HomeWeeklySalesChart(
                  days: days,
                  selectedIndex: _selectedIndex,
                  onSelect: _select,
                ),
                SizedBox(height: 14.h),
                const HomeWeeklySalesLegend(),
              ],
            ),
    );
  }
}
