// lib/domain/usecases/save_profile_usecase.dart

import 'dart:io';

import '../repositories/user_repository.dart';

class SaveProfileUsecase {
  final UserRepository repository;

  SaveProfileUsecase(this.repository);

  Future<void> call({
    required String alias,
    required int avatarId,
    File? avatarImage,
  }) =>
      repository.saveProfile(
        alias: alias,
        avatarId: avatarId,
        avatarImage: avatarImage,
      );
}