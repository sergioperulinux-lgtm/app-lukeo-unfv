import '../repositories/user_repository.dart';

class LogoutUserUsecase {
  final UserRepository repository;
  LogoutUserUsecase(this.repository);
  Future<void> call() => repository.logout();
}
