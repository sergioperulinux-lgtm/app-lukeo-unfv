// lib/core/widgets/lukeo_user_avatar.dart
//
// Widget centralizado para mostrar el avatar del usuario en TODA la app
// (home, perfil, comunidad, chat, etc.).
//
// Prioridad de imagen:
//   1. avatarUrl  → foto subida a Supabase Storage (CachedNetworkImage)
//   2. avatarId   → asset local predefinido (0=male, 1=female, 2=landscape)
//   3. fallback   → ícono genérico si todo falla
//
// Uso:
//   LukeoUserAvatar(user: state.user, radius: 28)

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../domain/models/app_user.dart';
import '../theme/app_colors.dart';

class LukeoUserAvatar extends StatelessWidget {
  final AppUser? user;
  final double radius;
  final VoidCallback? onTap;

  const LukeoUserAvatar({
    super.key,
    required this.user,
    this.radius = 28,
    this.onTap,
  });

  static String avatarAssetPath(int avatarId) {
    switch (avatarId) {
      case 1:
        return 'assets/images/avatar_female.png';
      case 2:
        return 'assets/images/avatar_landscape.png';
      default:
        return 'assets/images/avatar_male.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = user?.avatarUrl;
    final avatarId = user?.avatarId ?? 0;

    Widget avatar;

    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      // Foto subida por el usuario → red con caché local automático
      avatar = CachedNetworkImage(
        imageUrl: avatarUrl,
        fit: BoxFit.cover,
        width: radius * 2,
        height: radius * 2,
        placeholder: (context, url) => _AvatarAsset(
          avatarId: avatarId,
          radius: radius,
        ),
        errorWidget: (context, url, error) => _AvatarFallbackIcon(
          radius: radius,
        ),
      );
    } else {
      // Avatar predefinido
      avatar = _AvatarAsset(avatarId: avatarId, radius: radius);
    }

    final clipped = ClipOval(
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: avatar,
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: clipped);
    }

    return clipped;
  }
}

class _AvatarAsset extends StatelessWidget {
  final int avatarId;
  final double radius;

  const _AvatarAsset({required this.avatarId, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      LukeoUserAvatar.avatarAssetPath(avatarId),
      fit: BoxFit.cover,
      width: radius * 2,
      height: radius * 2,
      errorBuilder: (context, error, stack) => _AvatarFallbackIcon(radius: radius),
    );
  }
}

class _AvatarFallbackIcon extends StatelessWidget {
  final double radius;

  const _AvatarFallbackIcon({required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      color: AppColors.primary.withValues(alpha: .12),
      child: Icon(
        Icons.person_rounded,
        color: AppColors.primary,
        size: radius,
      ),
    );
  }
}