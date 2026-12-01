abstract final class ReportPeriod {
  static DateTime Function() clock = DateTime.now;

  static DateTime yearToDateStart() => DateTime(clock().year, 1, 1);

  static DateTime yearToDateEnd() => clock();
}
