class DateHelper {
  static bool isWeekend(DateTime date) => date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  static DateTime startOfWeek(DateTime date) => date.subtract(Duration(days: date.weekday - 1));
}
