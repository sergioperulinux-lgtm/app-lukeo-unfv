import '../../domain/models/menu_day.dart';
import '../../domain/models/weekly_menu.dart';
import '../../domain/repositories/menu_repository.dart';
import '../datasources/local/menu_local_datasource.dart';
import '../datasources/remote/menu_remote_datasource.dart';

class MenuRepositoryImpl implements MenuRepository {
  final MenuLocalDatasource local;
  final MenuRemoteDatasource remote;
  MenuRepositoryImpl({required this.local, required this.remote});

  @override
  Future<WeeklyMenu> getWeeklyMenu(String anexo) async {
    try {
      final menu = await remote.getWeeklyMenu(anexo);
      local.saveCached(menu);
      return menu;
    } catch (_) {
      final cached = local.getCached(anexo);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<MenuDay?> getTodayMenu(String anexo) async => (await getWeeklyMenu(anexo)).today;
}
