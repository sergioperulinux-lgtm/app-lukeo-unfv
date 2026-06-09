import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_user.dart';
import '../../domain/models/connection_status.dart';
import '../../domain/models/menu_day.dart';
import '../../domain/models/reservation_status.dart';
import '../../domain/repositories/menu_repository.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../../domain/repositories/user_repository.dart';

class HomeState {
  final bool loading;
  final AppUser? user;
  final MenuDay? todayMenu;
  final ReservationStatus? reservationStatus;
  final ConnectionStatus connection;
  final String? error;

  const HomeState({
    this.loading = true,
    this.user,
    this.todayMenu,
    this.reservationStatus,
    this.connection = ConnectionStatus.online,
    this.error,
  });

  HomeState copyWith({
    bool? loading,
    AppUser? user,
    MenuDay? todayMenu,
    ReservationStatus? reservationStatus,
    ConnectionStatus? connection,
    String? error,
  }) {
    return HomeState(
      loading: loading ?? this.loading,
      user: user ?? this.user,
      todayMenu: todayMenu ?? this.todayMenu,
      reservationStatus: reservationStatus ?? this.reservationStatus,
      connection: connection ?? this.connection,
      error: error,
    );
  }
}

class HomeController extends StateNotifier<HomeState> {
  final UserRepository userRepository;
  final MenuRepository menuRepository;
  final ReservationRepository reservationRepository;
  final ConnectionStatus connection;

  HomeController({
    required this.userRepository,
    required this.menuRepository,
    required this.reservationRepository,
    required this.connection,
  }) : super(
    HomeState(
      connection: connection,
    ),
  );

  Future<void> load() async {
    state = state.copyWith(
      loading: true,
    );

    try {
      final user = await userRepository.getCurrentUser();
      final anexo = user?.anexo ?? 'Ingeniería';

      final menu = user == null
          ? null
          : await menuRepository.getTodayMenu(
        anexo,
      );

      final reservation = await reservationRepository.getStatus(
        DateTime.now(),
        anexo: anexo,
      );

      state = HomeState(
        loading: false,
        user: user,
        todayMenu: menu,
        reservationStatus: reservation,
        connection: connection,
      );
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'No pudimos cargar el inicio.',
      );
    }
  }
}