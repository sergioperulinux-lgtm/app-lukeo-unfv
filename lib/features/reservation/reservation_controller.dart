import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_strings.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/reservation_status.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../../domain/repositories/user_repository.dart';

class ReservationState {
  final AppUser? user;
  final ReservationStatus? status;
  final bool loading;

  const ReservationState({
    this.user,
    this.status,
    this.loading = true,
  });
}

class ReservationController extends StateNotifier<ReservationState> {
  final UserRepository userRepository;
  final ReservationRepository reservationRepository;

  Timer? _timer;

  ReservationController({
    required this.userRepository,
    required this.reservationRepository,
  }) : super(const ReservationState());

  Future<void> start() async {
    await _tick();

    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => _tick(),
    );
  }

  Future<void> _tick() async {
    final user = await userRepository.getCurrentUser();
    final anexo = user?.anexo ?? 'Ingeniería';

    final status = await reservationRepository.getStatus(
      DateTime.now(),
      anexo: anexo,
    );

    state = ReservationState(
      user: user,
      status: status,
      loading: false,
    );
  }

  Future<void> copyCode() async {
    await Clipboard.setData(
      ClipboardData(
        text: state.user?.studentCode ?? '',
      ),
    );
  }

  Future<void> copyDni() async {
    await Clipboard.setData(
      ClipboardData(
        text: state.user?.dni ?? '',
      ),
    );
  }

  Future<void> openOfficialWeb() async {
    await launchUrl(
      Uri.parse(AppStrings.officialReservationUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}