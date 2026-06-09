import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/menu_status.dart';
import '../../domain/models/weekly_menu.dart';
import '../../domain/repositories/menu_repository.dart';
import '../../domain/repositories/user_repository.dart';

class MenuState {
  final MenuStatus status;
  final WeeklyMenu? weeklyMenu;
  final String anexo;
  final String? error;
  const MenuState({this.status = MenuStatus.loading, this.weeklyMenu, this.anexo = 'Ingeniería', this.error});
}

class MenuController extends StateNotifier<MenuState> {
  final MenuRepository menuRepository;
  final UserRepository userRepository;
  MenuController({required this.menuRepository, required this.userRepository}) : super(const MenuState());

  Future<void> load({String? anexo}) async {
    state = MenuState(status: MenuStatus.loading, anexo: anexo ?? state.anexo);
    try {
      final user = await userRepository.getCurrentUser();
      final selected = anexo ?? user?.anexo ?? 'Ingeniería';
      final menu = await menuRepository.getWeeklyMenu(selected);
      state = MenuState(status: menu.days.isEmpty ? MenuStatus.empty : MenuStatus.available, weeklyMenu: menu, anexo: selected);
    } catch (_) {
      state = MenuState(status: MenuStatus.error, anexo: state.anexo, error: 'No pudimos cargar el menú.');
    }
  }
}
