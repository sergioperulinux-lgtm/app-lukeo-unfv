import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/connection_status_provider.dart';
import '../core/storage/cache_service.dart';
import '../core/storage/preferences_service.dart';
import '../core/storage/secure_storage_service.dart';
import '../data/datasources/local/menu_local_datasource.dart';
import '../data/datasources/local/reservation_local_datasource.dart';
import '../data/datasources/local/settings_local_datasource.dart';
import '../data/datasources/local/user_local_datasource.dart';
import '../data/datasources/remote/menu_remote_datasource.dart';
import '../data/datasources/remote/notification_remote_datasource.dart';
import '../data/datasources/remote/reservation_remote_datasource.dart';
import '../data/datasources/remote/shifts_remote_datasource.dart';
import '../data/datasources/remote/user_remote_datasource.dart';
import '../data/repositories/menu_repository_impl.dart';
import '../data/repositories/notification_repository_impl.dart';
import '../data/repositories/reservation_repository_impl.dart';
import '../data/repositories/shifts_repository_impl.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/models/app_user_status.dart';
import '../domain/repositories/menu_repository.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/repositories/reservation_repository.dart';
import '../domain/repositories/shifts_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../features/home/home_controller.dart';
import '../features/menu/menu_controller.dart';
import '../features/notifications/notification_controller.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../features/profile/profile_controller.dart';
import '../features/reservation/reservation_controller.dart';
import '../features/shifts/shifts_controller.dart';
import '../features/splash/splash_controller.dart';

final secureStorageProvider = Provider((ref) => SecureStorageService());

final cacheServiceProvider = Provider((ref) => CacheService());

final userLocalDatasourceProvider = Provider(
      (ref) => UserLocalDatasource(
    preferences: PreferencesService.instance,
    secureStorage: ref.watch(secureStorageProvider),
  ),
);

final settingsLocalDatasourceProvider = Provider(
      (ref) => SettingsLocalDatasource(
    preferences: PreferencesService.instance,
  ),
);

final menuLocalDatasourceProvider = Provider(
      (ref) => MenuLocalDatasource(
    cache: ref.watch(cacheServiceProvider),
  ),
);

final reservationLocalDatasourceProvider = Provider(
      (ref) => ReservationLocalDatasource(),
);

final userRemoteDatasourceProvider = Provider(
      (ref) => UserRemoteDatasource(),
);

final menuRemoteDatasourceProvider = Provider(
      (ref) => MenuRemoteDatasource(),
);

final reservationRemoteDatasourceProvider = Provider(
      (ref) => ReservationRemoteDatasource(),
);

final shiftsRemoteDatasourceProvider = Provider(
      (ref) => ShiftsRemoteDatasource(),
);

final notificationRemoteDatasourceProvider = Provider(
      (ref) => NotificationRemoteDatasource(),
);

final userRepositoryProvider = Provider<UserRepository>(
      (ref) => UserRepositoryImpl(
    local: ref.watch(userLocalDatasourceProvider),
    remote: ref.watch(userRemoteDatasourceProvider),
  ),
);

final menuRepositoryProvider = Provider<MenuRepository>(
      (ref) => MenuRepositoryImpl(
    local: ref.watch(menuLocalDatasourceProvider),
    remote: ref.watch(menuRemoteDatasourceProvider),
  ),
);

final reservationRepositoryProvider = Provider<ReservationRepository>(
      (ref) => ReservationRepositoryImpl(
    local: ref.watch(reservationLocalDatasourceProvider),
    remote: ref.watch(reservationRemoteDatasourceProvider),
  ),
);

final shiftsRepositoryProvider = Provider<ShiftsRepository>(
      (ref) => ShiftsRepositoryImpl(
    remote: ref.watch(shiftsRemoteDatasourceProvider),
  ),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
      (ref) => NotificationRepositoryImpl(
    remote: ref.watch(notificationRemoteDatasourceProvider),
  ),
);

final appUserStatusProvider =
StateNotifierProvider<SplashController, AppUserStatus>(
      (ref) {
    return SplashController(
      userRepository: ref.watch(userRepositoryProvider),
    )..check();
  },
);

final onboardingControllerProvider =
StateNotifierProvider<OnboardingController, OnboardingState>(
      (ref) {
    return OnboardingController(
      ref: ref,
      userRepository: ref.watch(userRepositoryProvider),
    );
  },
);

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>(
      (ref) {
    return HomeController(
      userRepository: ref.watch(userRepositoryProvider),
      menuRepository: ref.watch(menuRepositoryProvider),
      reservationRepository: ref.watch(reservationRepositoryProvider),
      connection: ref.watch(connectionStatusProvider),
    )..load();
  },
);

final menuControllerProvider = StateNotifierProvider<MenuController, MenuState>(
      (ref) {
    return MenuController(
      menuRepository: ref.watch(menuRepositoryProvider),
      userRepository: ref.watch(userRepositoryProvider),
    )..load();
  },
);

final reservationControllerProvider =
StateNotifierProvider<ReservationController, ReservationState>(
      (ref) {
    return ReservationController(
      userRepository: ref.watch(userRepositoryProvider),
      reservationRepository: ref.watch(reservationRepositoryProvider),
    )..start();
  },
);

final shiftsControllerProvider =
StateNotifierProvider<ShiftsController, ShiftsState>(
      (ref) {
    return ShiftsController(
      shiftsRepository: ref.watch(shiftsRepositoryProvider),
      userRepository: ref.watch(userRepositoryProvider),
    )..load();
  },
);

final notificationControllerProvider =
StateNotifierProvider<NotificationController, NotificationState>(
      (ref) {
    return NotificationController(
      notificationRepository: ref.watch(notificationRepositoryProvider),
      userRepository: ref.watch(userRepositoryProvider),
    )..load();
  },
);

final profileControllerProvider =
StateNotifierProvider<ProfileController, ProfileState>(
      (ref) {
    return ProfileController(
      ref: ref,
      userRepository: ref.watch(userRepositoryProvider),
    )..load();
  },
);