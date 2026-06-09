import '../models/menu_day.dart';
import '../repositories/menu_repository.dart';

class GetTodayMenuUsecase {
  final MenuRepository repository;
  GetTodayMenuUsecase(this.repository);
  Future<MenuDay?> call(String anexo) => repository.getTodayMenu(anexo);
}
