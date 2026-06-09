import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_user_status.dart';
import '../../domain/repositories/user_repository.dart';

class SplashController extends StateNotifier<AppUserStatus> {
  final UserRepository userRepository;
  SplashController({required this.userRepository}) : super(AppUserStatus.checking);

  Future<void> check() async {
    await Future.delayed(const Duration(milliseconds: 900));
    try {
      state = await userRepository.checkStatus();
    } catch (_) {
      state = AppUserStatus.error;
    }
  }
}
