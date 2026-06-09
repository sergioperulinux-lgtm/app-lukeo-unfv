import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/app_providers.dart';
import '../../core/widgets/lukeo_app_bar.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import '../../core/widgets/lukeo_loading.dart';
import 'widgets/copy_credentials_buttons.dart';
import 'widgets/countdown_card.dart';
import 'widgets/open_official_web_button.dart';
import 'widgets/reservation_state_card.dart';
import 'widgets/student_credentials_card.dart';

class ReservationScreen extends ConsumerWidget {
  const ReservationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reservationControllerProvider);
    final controller = ref.read(reservationControllerProvider.notifier);
    return Scaffold(
      appBar: const LukeoAppBar(title: 'Reserva rápida'),
      bottomNavigationBar: const LukeoBottomNav(index: 0),
      body: state.loading
          ? const LukeoLoading()
          : ListView(padding: const EdgeInsets.all(20), children: [
              CountdownCard(status: state.status),
              const SizedBox(height: 14),
              ReservationStateCard(status: state.status),
              const SizedBox(height: 14),
              StudentCredentialsCard(user: state.user),
              const SizedBox(height: 14),
              CopyCredentialsButtons(onCopyCode: controller.copyCode, onCopyDni: controller.copyDni),
              const SizedBox(height: 14),
              OpenOfficialWebButton(onPressed: controller.openOfficialWeb),
            ]),
    );
  }
}
