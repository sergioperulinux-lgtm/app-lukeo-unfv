import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/app_providers.dart';
import '../../core/widgets/lukeo_app_bar.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_option_tile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileControllerProvider);
    return Scaffold(
      appBar: const LukeoAppBar(title: 'Mi perfil'),
      bottomNavigationBar: const LukeoBottomNav(index: 4),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ProfileHeader(user: state.user),
        const SizedBox(height: 16),
        ProfileOptionTile(icon: Icons.location_on, title: 'Anexo', value: state.user?.anexo ?? '-'),
        ProfileOptionTile(icon: Icons.badge, title: 'Código', value: state.user?.studentCode ?? '-'),
        ProfileOptionTile(icon: Icons.notifications, title: 'Notificaciones', value: (state.user?.notificationsEnabled ?? true) ? 'Activadas' : 'Desactivadas'),
        const SizedBox(height: 20),
        LogoutButton(onPressed: () => ref.read(profileControllerProvider.notifier).logout()),
      ]),
    );
  }
}
