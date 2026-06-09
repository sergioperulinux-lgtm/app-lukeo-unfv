import '../models/app_user_status.dart';
import '../repositories/user_repository.dart';

class CheckUserStatusUsecase {
  final UserRepository repository;
  CheckUserStatusUsecase(this.repository);
  Future<AppUserStatus> call() => repository.checkStatus();
}
