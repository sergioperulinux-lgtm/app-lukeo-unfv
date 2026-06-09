// lib/core/widgets/lukeo_bottom_nav.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';

class LukeoBottomNav extends StatelessWidget {
  final int index;
  const LukeoBottomNav({super.key, required this.index});

  static const _bg = Color(0xFF18181B);
  static const _active = Color(0xFFF07613);
  static const _inactive = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _bg,
        // Sombra hacia arriba para separarlo del contenido
        boxShadow: [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Inicio',
                isActive: index == 0,
                onTap: () => context.go(AppRoutes.home),
              ),
              _NavItem(
                icon: Icons.schedule_rounded,
                label: 'Turnos',
                isActive: index == 1,
                onTap: () => context.go(AppRoutes.shifts),
              ),
              _NavItem(
                icon: Icons.restaurant_menu_rounded,
                label: 'Menú',
                isActive: index == 2,
                onTap: () => context.go(AppRoutes.menu),
              ),
              _NavItem(
                icon: Icons.notifications_rounded,
                label: 'Alertas',
                isActive: index == 3,
                onTap: () => context.go(AppRoutes.notifications),
                badgeCount: 2,
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Perfil',
                isActive: index == 4,
                onTap: () => context.go(AppRoutes.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isActive
                        ? LukeoBottomNav._active
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isActive
                        ? Colors.white
                        : LukeoBottomNav._inactive,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: LukeoBottomNav._active,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: LukeoBottomNav._bg,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight:
                isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? LukeoBottomNav._active
                    : LukeoBottomNav._inactive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
