// lib/domain/repositories/user_repository.dart

import 'dart:io';

import '../models/app_user.dart';
import '../models/app_user_status.dart';

abstract class UserRepository {
  Future<AppUserStatus> checkStatus();

  Future<AppUser?> getCurrentUser();

  Future<void> saveStudentData({
    required String studentCode,
    required String dni,
    required String anexo,
    File? avatarImage,
  });

  /// [avatarImage] es la foto custom que el usuario tomó o eligió.
  /// Si es null se usa el avatar predefinido (avatarId).
  Future<void> saveProfile({
    required String alias,
    required int avatarId,
    File? avatarImage,
  });

  Future<void> loginWithCode({
    required String studentCode,
  });

  Future<void> updateUser(AppUser user);

  Future<void> logout();
}