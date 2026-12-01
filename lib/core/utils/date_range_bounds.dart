abstract final class DateRangeBounds {
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime? lastForFrom({required DateTime to, DateTime? lastDate}) {
    final bound = _day(to);
    if (lastDate == null) return bound;
    return bound.isBefore(lastDate) ? bound : lastDate;
  }

  static DateTime? firstForTo({required DateTime from, DateTime? firstDate}) {
    final bound = _day(from);
    if (firstDate == null) return bound;
    return bound.isAfter(firstDate) ? bound : firstDate;
  }

  static bool isValid(DateTime from, DateTime to) =>
      !_day(from).isAfter(_day(to));
}
