// lib/features/profile/widgets/profile_header.dart

import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../core/widgets/lukeo_user_avatar.dart';
import '../../../domain/models/app_user.dart';

class ProfileHeader extends StatelessWidget {
  final AppUser? user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return LukeoCard(
      child: Row(
        children: [
          // FIX: usa LukeoUserAvatar → muestra foto custom si existe
          LukeoUserAvatar(user: user, radius: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.alias ?? 'Estudiante',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text('Anexo: ${user?.anexo ?? '-'}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}