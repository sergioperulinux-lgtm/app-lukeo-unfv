import 'menu_day.dart';

class WeeklyMenu {
  final String anexo;
  final DateTime weekStart;
  final List<MenuDay> days;

  const WeeklyMenu({required this.anexo, required this.weekStart, required this.days});

  MenuDay? get today {
    final now = DateTime.now();
    for (final day in days) {
      if (day.date.year == now.year && day.date.month == now.month && day.date.day == now.day) return day;
    }
    return days.isNotEmpty ? days.first : null;
  }
}
