import '../../../core/storage/cache_service.dart';
import '../../../domain/models/weekly_menu.dart';

class MenuLocalDatasource {
  final CacheService cache;
  MenuLocalDatasource({required this.cache});

  WeeklyMenu? getCached(String anexo) => cache.get<WeeklyMenu>('weekly_menu_$anexo');
  void saveCached(WeeklyMenu menu) => cache.set('weekly_menu_${menu.anexo}', menu);
}
