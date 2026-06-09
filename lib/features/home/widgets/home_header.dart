import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/app_user.dart';

class HomeHeader extends StatelessWidget {
  final AppUser? user;
  const HomeHeader({super.key, this.user});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LUKEO', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primary)),
          const SizedBox(height: 8),
          Text('¡Hola, ${user?.alias ?? 'Estudiante'}! 👋', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          Text('Anexo: ${user?.anexo ?? 'Ingeniería'}', style: const TextStyle(color: AppColors.textMuted)),
        ])),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
      ]);
}
