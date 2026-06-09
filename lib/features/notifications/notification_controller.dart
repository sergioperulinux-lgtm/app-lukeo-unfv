import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/models/notification_preference.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/repositories/user_repository.dart';

class NotificationState {
  final bool loading;
  final bool saving;
  final NotificationPreference preference;
  final String? error;

  const NotificationState({
    this.loading = true,
    this.saving = false,
    this.preference = const NotificationPreference(),
    this.error,
  });

  NotificationState copyWith({
    bool? loading,
    bool? saving,
    NotificationPreference? preference,
    String? error,
  }) {
    return NotificationState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      preference: preference ?? this.preference,
      error: error,
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  final NotificationRepository notificationRepository;
  final UserRepository userRepository;

  NotificationController({
    required this.notificationRepository,
    required this.userRepository,
  }) : super(const NotificationState());

  Future<void> load() async {
    state = state.copyWith(
      loading: true,
      error: null,
    );

    try {
      final user = await userRepository.getCurrentUser();

      if (user == null || user.studentCode.isEmpty) {
        state = state.copyWith(
          loading: false,
          error: 'No se encontró el estudiante actual.',
        );
        return;
      }

      final preference = await notificationRepository.getPreferences(
        studentCode: user.studentCode,
      );

      state = NotificationState(
        loading: false,
        preference: preference,
      );
    } on AppException catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.message,
      );
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'No se pudo cargar las alertas.',
      );
    }
  }

  Future<bool> update(
      NotificationPreference preference,
      ) async {
    state = state.copyWith(
      saving: true,
      error: null,
    );

    try {
      final user = await userRepository.getCurrentUser();

      if (user == null || user.studentCode.isEmpty) {
        state = state.copyWith(
          saving: false,
          error: 'No se encontró el estudiante actual.',
        );
        return false;
      }

      final saved = await notificationRepository.savePreferences(
        studentCode: user.studentCode,
        preference: preference,
      );

      state = NotificationState(
        loading: false,
        saving: false,
        preference: saved,
      );

      return true;
    } on AppException catch (e) {
      state = state.copyWith(
        saving: false,
        error: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        saving: false,
        error: 'No se pudo guardar las alertas.',
      );
      return false;
    }
  }

  Future<bool> requestPermission() async {
    return notificationRepository.requestPermission();
  }

  Future<bool> test() async {
    try {
      await notificationRepository.sendTestNotification();
      return true;
    } catch (_) {
      state = state.copyWith(
        error: 'No se pudo enviar la notificación de prueba.',
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(
      error: null,
    );
  }
}