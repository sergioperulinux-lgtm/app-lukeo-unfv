import '../models/weekly_menu.dart';
import '../repositories/menu_repository.dart';

class GetWeeklyMenuUsecase {
  final MenuRepository repository;
  GetWeeklyMenuUsecase(this.repository);
  Future<WeeklyMenu> call(String anexo) => repository.getWeeklyMenu(anexo);
}
