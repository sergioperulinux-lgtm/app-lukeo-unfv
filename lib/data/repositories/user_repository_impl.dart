// lib/data/repositories/user_repository_impl.dart

import 'dart:io';

import '../../core/errors/app_exception.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/app_user_status.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/user_local_datasource.dart';
import '../datasources/remote/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDatasource local;
  final UserRemoteDatasource remote;

  UserRepositoryImpl({
    required this.local,
    required this.remote,
  });

  @override
  Future<AppUserStatus> checkStatus() {
    return local.checkStatus();
  }

  @override
  Future<AppUser?> getCurrentUser() {
    return local.getUser();
  }

  @override
  Future<void> saveStudentData({
    required String studentCode,
    required String dni,
    required String anexo,
    File? avatarImage,
  }) async {
    await local.saveStudentData(
      studentCode: studentCode,
      dni: dni,
      anexo: anexo,
    );

    if (avatarImage != null) {
      final uploadedUrl = await remote.uploadAvatar(
        imageFile: avatarImage,
        userId: studentCode,
      );
      await local.saveAvatarUrl(uploadedUrl);
    }
  }

  @override
  Future<void> saveProfile({
    required String alias,
    required int avatarId,
    File? avatarImage,
  }) async {
    final currentUser = await local.getUser();

    if (currentUser == null) {
      throw const AppException(
        'Primero debes registrar tu código de alumno y DNI.',
        code: 'LOCAL_USER_NOT_FOUND',
      );
    }

    // 1. Si el usuario eligió una foto, subirla ANTES de registrar
    String? uploadedAvatarUrl;
    if (avatarImage != null) {
      uploadedAvatarUrl = await remote.uploadAvatar(
        imageFile: avatarImage,
        userId: currentUser.studentCode,
      );
      // Guardar URL localmente de inmediato por si algo falla después
      await local.saveAvatarUrl(uploadedAvatarUrl);
    }

    final deviceId = await local.getOrCreateDeviceId();

    // 2. Registrar en Supabase enviando avatarUrl para guardarlo en la BD
    final result = await remote.registerStudent(
      studentCode: currentUser.studentCode,
      dni: currentUser.dni,
      anexo: currentUser.anexo,
      alias: alias,
      avatarId: avatarId,
      deviceId: deviceId,
      avatarUrl: uploadedAvatarUrl,
    );

    final sessionToken = result.sessionToken;

    if (sessionToken == null || sessionToken.isEmpty) {
      throw const AppException(
        'No se pudo guardar la sesión del estudiante.',
        code: 'MISSING_SESSION_TOKEN',
      );
    }

    await local.saveSessionToken(sessionToken);

    // 3. Persistir usuario completo
    // Prioridad de avatarUrl: lo que subimos > lo que devuelve Supabase > lo que había guardado
    final finalAvatarUrl =
        uploadedAvatarUrl ?? result.avatarUrl ?? local.getAvatarUrl();

    await local.updateUser(
      AppUser(
        studentCode: result.studentCode,
        dni: currentUser.dni,
        anexo: result.anexoName,
        alias: result.alias,
        avatarId: result.avatarId,
        avatarUrl: finalAvatarUrl,
        notificationsEnabled: currentUser.notificationsEnabled,
        hasCompletedOnboarding: true,
      ),
    );
  }

  @override
  Future<void> loginWithCode({
    required String studentCode,
  }) async {
    final deviceId = await local.getOrCreateDeviceId();
    final sessionToken = await local.getSessionToken();

    final result = await remote.loginStudent(
      studentCode: studentCode,
      deviceId: deviceId,
      sessionToken: sessionToken ?? '',
    );

    final storedDni = await local.getStoredDni();
    // Al hacer login: usa la URL que devuelve Supabase (fuente de verdad)
    // y si no viene, usa la guardada localmente
    final existingAvatarUrl = result.avatarUrl ?? local.getAvatarUrl();

    if (existingAvatarUrl != null) {
      await local.saveAvatarUrl(existingAvatarUrl);
    }

    await local.updateUser(
      AppUser(
        studentCode: result.studentCode,
        dni: storedDni,
        anexo: result.anexoName,
        alias: result.alias,
        avatarId: result.avatarId,
        avatarUrl: existingAvatarUrl,
        notificationsEnabled: true,
        hasCompletedOnboarding: true,
      ),
    );
  }

  @override
  Future<void> updateUser(AppUser user) {
    return local.updateUser(user);
  }

  @override
  Future<void> logout() {
    return local.clear();
  }
}