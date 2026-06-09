import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class GetCurrentUserUsecase {
  final UserRepository repository;
  GetCurrentUserUsecase(this.repository);
  Future<AppUser?> call() => repository.getCurrentUser();
}
