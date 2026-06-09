// lib/core/widgets/lukeo_drawer.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../core/constants/app_routes.dart';
import '../../domain/models/app_user.dart';
import 'lukeo_user_avatar.dart';

class LukeoDrawer extends ConsumerWidget {
  const LukeoDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // FIX: usa profileControllerProvider en lugar de homeControllerProvider
    // porque el drawer se usa en múltiples pantallas, no solo en home.
    // profileControllerProvider siempre está disponible globalmente.
    final user = ref.watch(profileControllerProvider).user;

    return Drawer(
      backgroundColor: const Color(0xFFFFFBF7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(user: user),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel(text: 'NAVEGACIÓN'),
                    const SizedBox(height: 6),
                    _DrawerItem(
                      icon: Icons.home_rounded,
                      iconBg: const Color(0xFFF07613),
                      iconColor: Colors.white,
                      label: 'Inicio',
                      isActive: true,
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.home);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.restaurant_menu_rounded,
                      iconBg: const Color(0xFFDCFCE7),
                      iconColor: const Color(0xFF16A34A),
                      label: 'Menú',
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.menu);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.schedule_rounded,
                      iconBg: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFD97706),
                      label: 'Turnos',
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.shifts);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.groups_rounded,
                      iconBg: const Color(0xFFFCE7F3),
                      iconColor: const Color(0xFFDB2777),
                      label: 'Comunidad',
                      badge: 'Nuevo',
                      badgeColor: const Color(0xFFDB2777),
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.community);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.notifications_rounded,
                      iconBg: const Color(0xFFDBEAFE),
                      iconColor: const Color(0xFF2563EB),
                      label: 'Alertas',
                      badge: '2',
                      badgeColor: const Color(0xFF2563EB),
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.notifications);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.headphones_rounded,
                      iconBg: const Color(0xFFF3F4F6),
                      iconColor: const Color(0xFF6B7280),
                      label: 'Soporte',
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.support);
                      },
                    ),
                    _DrawerItem(
                      icon: Icons.person_rounded,
                      iconBg: const Color(0xFFF3F4F6),
                      iconColor: const Color(0xFF6B7280),
                      label: 'Mi perfil',
                      onTap: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.profile);
                      },
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, thickness: 0.5),
                    const SizedBox(height: 8),
                    _DrawerItem(
                      icon: Icons.logout_rounded,
                      iconBg: const Color(0xFFFEE2E2),
                      iconColor: const Color(0xFFDC2626),
                      label: 'Cerrar sesión',
                      labelColor: const Color(0xFFDC2626),
                      showArrow: false,
                      onTap: () async {
                        Navigator.pop(context);
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(20)),
                            title: const Text(
                              '¿Cerrar sesión?',
                              style: TextStyle(
                                  fontWeight: FontWeight.w900),
                            ),
                            content: const Text(
                                'Tendrás que volver a ingresar tu código.'),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text(
                                  'Salir',
                                  style: TextStyle(
                                      color: Color(0xFFDC2626)),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          await ref
                              .read(profileControllerProvider.notifier)
                              .logout();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HEADER OSCURO
// ─────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  final AppUser? user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final alias = user?.alias ?? 'Estudiante';
    final anexo = user?.anexo ?? 'UNFV';

    return Container(
      width: double.infinity,
      color: const Color(0xFF18181B),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LukeoUserAvatar(user: user, radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alias,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      anexo,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              context.go(AppRoutes.reservation);
            },
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF07613),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reserva rápida',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Turno de hoy disponible',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// ÍTEM DEL DRAWER
// ─────────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final String? badge;
  final Color? badgeColor;
  final bool isActive;
  final bool showArrow;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.badge,
    this.badgeColor,
    this.isActive = false,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFFFFF3E8)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                  isActive ? FontWeight.w700 : FontWeight.w500,
                  color: labelColor ??
                      (isActive
                          ? const Color(0xFFF07613)
                          : const Color(0xFF18181B)),
                ),
              ),
            ),
            if (badge != null && badgeColor != null)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else if (showArrow)
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: isActive
                    ? const Color(0xFFF07613)
                    : const Color(0xFF9CA3AF),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// LABEL DE SECCIÓN
// ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF9CA3AF),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}