import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/app_providers.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/app_user_status.dart';
import '../../domain/repositories/user_repository.dart';

class ProfileState {
  final bool loading;
  final AppUser? user;
  const ProfileState({this.loading = true, this.user});
}

class ProfileController extends StateNotifier<ProfileState> {
  final Ref ref;
  final UserRepository userRepository;
  ProfileController({required this.ref, required this.userRepository}) : super(const ProfileState());
  Future<void> load() async => state = ProfileState(loading: false, user: await userRepository.getCurrentUser());
  Future<void> logout() async { await userRepository.logout(); ref.read(appUserStatusProvider.notifier).state = AppUserStatus.firstTime; }
}
