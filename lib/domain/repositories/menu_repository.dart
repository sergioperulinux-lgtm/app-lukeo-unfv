import '../models/menu_day.dart';
import '../models/weekly_menu.dart';

abstract class MenuRepository {
  Future<WeeklyMenu> getWeeklyMenu(String anexo);
  Future<MenuDay?> getTodayMenu(String anexo);
}
