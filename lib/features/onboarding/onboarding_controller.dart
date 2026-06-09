// lib/features/onboarding/onboarding_controller.dart

import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/models/app_user_status.dart';
import '../../domain/repositories/user_repository.dart';

class OnboardingState {
  final bool loading;
  final String? error;
  final bool redirectToStudentData;

  const OnboardingState({
    this.loading = false,
    this.error,
    this.redirectToStudentData = false,
  });

  OnboardingState copyWith({
    bool? loading,
    String? error,
    bool? redirectToStudentData,
  }) {
    return OnboardingState(
      loading: loading ?? this.loading,
      error: error,
      redirectToStudentData:
      redirectToStudentData ?? this.redirectToStudentData,
    );
  }
}

class OnboardingController extends StateNotifier<OnboardingState> {
  final Ref ref;
  final UserRepository userRepository;

  OnboardingController({
    required this.ref,
    required this.userRepository,
  }) : super(const OnboardingState());

  Future<bool> saveStudentData(
      String code,
      String dni,
      String anexo, {
        File? avatarImage,
      }) async {
    state = const OnboardingState(loading: true);

    try {
      await userRepository.saveStudentData(
        studentCode: code,
        dni: dni,
        anexo: anexo,
        avatarImage: avatarImage,
      );

      ref.read(appUserStatusProvider.notifier).state =
          AppUserStatus.needsProfile;

      state = const OnboardingState();
      return true;
    } on AppException catch (e) {
      state = OnboardingState(error: e.message);
      return false;
    } catch (_) {
      state = const OnboardingState(
        error: 'No se pudo guardar los datos del estudiante.',
      );
      return false;
    }
  }

  /// FIX: ahora recibe [avatarImage] (la foto que el usuario eligió/tomó).
  /// Si es null, se usa el avatar predefinido por [avatarId].
  Future<bool> saveProfile(
      String alias,
      int avatarId, {
        File? avatarImage,
      }) async {
    state = const OnboardingState(loading: true);

    try {
      await userRepository.saveProfile(
        alias: alias,
        avatarId: avatarId,
        avatarImage: avatarImage, // FIX: se pasa la foto al repositorio
      );

      ref.read(appUserStatusProvider.notifier).state = AppUserStatus.ready;

      state = const OnboardingState();
      return true;
    } on AppException catch (e) {
      state = OnboardingState(error: e.message);
      return false;
    } catch (_) {
      state = const OnboardingState(
        error: 'No se pudo completar el registro.',
      );
      return false;
    }
  }

  Future<bool> login(String studentCode) async {
    state = const OnboardingState(loading: true);

    try {
      await userRepository.loginWithCode(studentCode: studentCode);

      ref.read(appUserStatusProvider.notifier).state = AppUserStatus.ready;

      state = const OnboardingState();
      return true;
    } on AppException catch (e) {
      final redirect =
          e.code == 'REQUIRES_REGISTRATION' || e.code == 'REQUIRES_DNI';

      state = OnboardingState(
        error: e.message,
        redirectToStudentData: redirect,
      );

      return false;
    } catch (_) {
      state = const OnboardingState(
        error: 'No se pudo iniciar sesión. Intenta nuevamente.',
      );

      return false;
    }
  }

  void markReady() {
    ref.read(appUserStatusProvider.notifier).state = AppUserStatus.ready;
  }

  void clearError() {
    state = const OnboardingState();
  }
}