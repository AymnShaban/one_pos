part of '../../home_imports.dart';

class HomeWeeklySalesDay extends Equatable {
  final DateTime date;
  final double? total;
  final int? invoiceCount;
  final double ratio;
  final bool isToday;
  final bool isPeak;

  const HomeWeeklySalesDay({
    required this.date,
    required this.total,
    required this.ratio,
    this.invoiceCount,
    this.isToday = false,
    this.isPeak = false,
  });

  bool get hasValue => (total ?? 0) > 0;

  @override
  List<Object?> get props => [
    date,
    total,
    invoiceCount,
    ratio,
    isToday,
    isPeak,
  ];
}

class HomeWeeklySalesData extends Equatable {
  final List<HomeWeeklySalesDay> days;

  const HomeWeeklySalesData({this.days = const []});

  factory HomeWeeklySalesData.fromDailySales(
    List<DailySaleEntry> all,
    DateTime now,
  ) {
    if (all.isEmpty) return const HomeWeeklySalesData();
    final dates = [
      for (var offset = 6; offset >= 0; offset--)
        DateTime(now.year, now.month, now.day - offset),
    ];
    final totals = <double?>[];
    final counts = <int?>[];
    for (final date in dates) {
      final inFeedMonth = date.year == now.year && date.month == now.month;
      final entries = inFeedMonth
          ? all.where((e) => e.day == date.day).toList()
          : const <DailySaleEntry>[];
      totals.add(
        inFeedMonth ? entries.fold<double>(0, (sum, e) => sum + e.total) : null,
      );
      final reported =
          entries.isNotEmpty && entries.every((e) => e.invoiceCount != null);
      counts.add(
        reported
            ? entries.fold<int>(0, (sum, e) => sum + e.invoiceCount!)
            : null,
      );
    }
    final max = totals.fold<double>(0, (m, v) => (v ?? 0) > m ? v! : m);
    final today = DateTime(now.year, now.month, now.day);
    return HomeWeeklySalesData(
      days: [
        for (var i = 0; i < dates.length; i++)
          HomeWeeklySalesDay(
            date: dates[i],
            total: totals[i],
            invoiceCount: counts[i],
            ratio: max == 0 ? 0 : (totals[i] ?? 0) / max,
            isToday: dates[i] == today,
            isPeak: max > 0 && totals[i] == max,
          ),
      ],
    );
  }

  bool get isEmpty => days.isEmpty;

  @override
  List<Object?> get props => [days];
}
