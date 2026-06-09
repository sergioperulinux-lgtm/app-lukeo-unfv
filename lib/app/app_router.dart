// lib/app/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../domain/models/app_user_status.dart';
import '../features/home/home_screen.dart';
import '../features/menu/weekly_menu_screen.dart';
import '../features/notifications/notification_settings_screen.dart';
import '../features/onboarding/login_screen.dart';
import '../features/onboarding/profile_setup_screen.dart';
import '../features/onboarding/student_data_screen.dart';
import '../features/onboarding/success_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reservation/reservation_screen.dart';
import '../features/shifts/shifts_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_providers.dart';

// FIX: usamos un ChangeNotifier separado para el status del usuario.
// Esto evita que el GoRouter se RECREE cada vez que el status cambia
// (lo que antes destruía el estado de navegación y causaba errores en el registro).
// En vez de eso, el router escucha cambios con refreshListenable y solo
// re-evalúa el redirect, sin destruir el router ni las pantallas activas.
class AppUserStatusNotifier extends ChangeNotifier {
  AppUserStatus _status = AppUserStatus.checking;

  AppUserStatus get status => _status;

  void update(AppUserStatus newStatus) {
    if (_status == newStatus) return;
    _status = newStatus;
    notifyListeners();
  }
}

final appUserStatusNotifierProvider =
Provider<AppUserStatusNotifier>((ref) {
  final notifier = AppUserStatusNotifier();

  // Escucha cambios en el status real y propaga al ChangeNotifier
  ref.listen<AppUserStatus>(appUserStatusProvider, (_, next) {
    notifier.update(next);
  });

  // Inicializar con el valor actual
  notifier.update(ref.read(appUserStatusProvider));

  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final statusNotifier = ref.watch(appUserStatusNotifierProvider);

  // FIX: el router se crea UNA SOLA VEZ y usa refreshListenable
  // para re-evaluar el redirect sin recrear el router completo
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: statusNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final status = statusNotifier.status;

      final onboardingRoutes = {
        AppRoutes.welcome,
        AppRoutes.login,
        AppRoutes.studentData,
        AppRoutes.profileSetup,
        AppRoutes.success,
      };

      final publicRoutes = {
        AppRoutes.splash,
        ...onboardingRoutes,
      };

      if (status == AppUserStatus.checking) {
        if (location == AppRoutes.splash) return null;
        return AppRoutes.splash;
      }

      if (status == AppUserStatus.firstTime) {
        if (onboardingRoutes.contains(location)) return null;
        return AppRoutes.welcome;
      }

      if (status == AppUserStatus.needsStudentData) {
        if (location == AppRoutes.studentData ||
            location == AppRoutes.profileSetup ||
            location == AppRoutes.success) {
          return null;
        }
        return AppRoutes.studentData;
      }

      if (status == AppUserStatus.needsProfile) {
        if (location == AppRoutes.profileSetup ||
            location == AppRoutes.studentData ||
            location == AppRoutes.success) {
          return null;
        }
        return AppRoutes.profileSetup;
      }

      if (status == AppUserStatus.ready) {
        if (publicRoutes.contains(location)) return AppRoutes.home;
        return null;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentData,
        builder: (context, state) => const StudentDataScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.success,
        builder: (context, state) => const SuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.menu,
        builder: (context, state) => const WeeklyMenuScreen(),
      ),
      GoRoute(
        path: AppRoutes.reservation,
        builder: (context, state) => const ReservationScreen(),
      ),
      GoRoute(
        path: AppRoutes.shifts,
        builder: (context, state) => const ShiftsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.community,
        builder: (context, state) => const _ComingSoonScreen(
          title: 'Comunidad',
          icon: Icons.groups_rounded,
          description:
          'El chat de la comunidad estará disponible muy pronto.',
        ),
      ),
      GoRoute(
        path: AppRoutes.support,
        builder: (context, state) => const _ComingSoonScreen(
          title: 'Soporte',
          icon: Icons.headphones_rounded,
          description: 'El canal de ayuda estará disponible muy pronto.',
        ),
      ),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Ruta no encontrada')),
    ),
  );

  // Dispose del router cuando el provider se destruye
  ref.onDispose(router.dispose);

  return router;
});

class _ComingSoonScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const _ComingSoonScreen({
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 72, color: const Color(0xFFF07613)),
              const SizedBox(height: 20),
              Text(
                'Próximamente',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}