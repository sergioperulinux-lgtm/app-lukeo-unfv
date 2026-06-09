// lib/features/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import '../../core/widgets/lukeo_drawer.dart';
import '../../core/widgets/lukeo_user_avatar.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/menu_day.dart';
import '../../domain/models/reservation_status.dart';
import '../../domain/models/shift_status.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _bg = Color(0xFFFFFBF7);
  static const _dark = Color(0xFF18181B);
  static const _primary = Color(0xFFF07613);
  static const _green = Color(0xFF16A34A);
  static const _muted = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);

    // Turno con más raciones disponibles (el que más le conviene al estudiante)
    final bestShift = _getBestShift(ref);

    return Scaffold(
      backgroundColor: _bg,
      bottomNavigationBar: const LukeoBottomNav(index: 0),
      drawer: const LukeoDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          color: _primary,
          onRefresh: () async {
            await ref.read(homeControllerProvider.notifier).load();
            ref.invalidate(shiftsControllerProvider);
          },
          child: state.loading
              ? const _HomeLoading()
              : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _TopBar(
                onNotifications: () =>
                    context.go(AppRoutes.notifications),
              ),
              const SizedBox(height: 14),
              _ProfileRow(
                user: state.user,
                onReserva: () => context.go(AppRoutes.reservation),
              ),
              const SizedBox(height: 12),
              _ReservationCard(
                status: state.reservationStatus,
                onTap: () => context.go(AppRoutes.reservation),
              ),
              const SizedBox(height: 14),
              _SectionLabel(text: 'DE HOY'),
              const SizedBox(height: 7),
              _TodayGroup(
                menu: state.todayMenu,
                bestShift: bestShift,
                onMenu: () => context.go(AppRoutes.menu),
                onShift: () => context.go(AppRoutes.reservation),
              ),
              const SizedBox(height: 14),
              _SectionLabel(text: 'SOCIAL'),
              const SizedBox(height: 7),
              _CommunityCard(
                onTap: () => context.go(AppRoutes.community),
              ),
              const SizedBox(height: 14),
              _SectionLabel(text: 'MÁS'),
              const SizedBox(height: 7),
              _MoreGrid(
                onAlertas: () => context.go(AppRoutes.notifications),
                onSoporte: () => context.go(AppRoutes.support),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Devuelve el turno con más raciones disponibles.
  /// Si todos están agotados, devuelve el primero.
  ShiftStatus? _getBestShift(WidgetRef ref) {
    final shifts = ref.watch(shiftsControllerProvider).shifts;
    if (shifts.isEmpty) return null;
    return shifts.reduce((a, b) =>
    a.availableSlots >= b.availableSlots ? a : b);
  }
}

// ─────────────────────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onNotifications;
  const _TopBar({required this.onNotifications});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Builder(
          builder: (ctx) => GestureDetector(
            onTap: () => Scaffold.of(ctx).openDrawer(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .07),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.menu_rounded, size: 22,
                    color: Color(0xFF18181B)),
              ),
            ),
          ),
        ),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: onNotifications,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .07),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.notifications_none_rounded,
                      size: 22, color: Color(0xFF18181B)),
                ),
              ),
            ),
            Positioned(
              top: -1,
              right: -1,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: HomeScreen._primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Text('2',
                      style: TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// PROFILE ROW — nombre + botón reserva rápida verde
// ─────────────────────────────────────────────────────────────

class _ProfileRow extends StatelessWidget {
  final AppUser? user;
  final VoidCallback onReserva;
  const _ProfileRow({required this.user, required this.onReserva});

  @override
  Widget build(BuildContext context) {
    final alias = user?.alias.trim();
    final name = (alias == null || alias.isEmpty) ? 'Estudiante' : alias;

    return Row(
      children: [
        LukeoUserAvatar(user: user, radius: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: HomeScreen._dark,
                ),
              ),
              Text(
                user?.anexo ?? 'UNFV',
                style: const TextStyle(
                    fontSize: 10, color: HomeScreen._muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Botón Reserva rápida — verde, icono rayo
        GestureDetector(
          onTap: onReserva,
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: HomeScreen._green,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 16, color: Colors.white),
                SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reserva',
                        style: TextStyle(
                            fontSize: 8,
                            color: Colors.white70,
                            height: 1)),
                    Text('rápida',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.2)),
                  ],
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded,
                    size: 12, color: Colors.white70),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// RESERVATION CARD — tarjeta negra con estado de reserva
// ─────────────────────────────────────────────────────────────

class _ReservationCard extends StatelessWidget {
  final ReservationStatus? status;
  final VoidCallback onTap;
  const _ReservationCard({required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final message = status?.message ?? 'Revisa tu reserva de hoy.';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: HomeScreen._dark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tu reserva de hoy',
                      style: TextStyle(
                          fontSize: 10, color: Color(0xFF9CA3AF))),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF14532D),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF86EFAC),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Confirmada',
                      style: TextStyle(
                          fontSize: 8,
                          color: Color(0xFFBBF7D0),
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SECTION LABEL
// ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Color(0xFF9CA3AF),
        letterSpacing: 0.6,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TODAY GROUP — menú + turno con raciones en una tarjeta
// ─────────────────────────────────────────────────────────────

class _TodayGroup extends StatelessWidget {
  final MenuDay? menu;
  final ShiftStatus? bestShift;
  final VoidCallback onMenu;
  final VoidCallback onShift;

  const _TodayGroup({
    required this.menu,
    required this.bestShift,
    required this.onMenu,
    required this.onShift,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        children: [
          // Menú de hoy
          _MenuRow(menu: menu, onTap: onMenu),
          const Divider(height: 1, thickness: 0.5,
              indent: 12, endIndent: 12,
              color: Color(0xFFF3F4F6)),
          // Turno con raciones
          _ShiftRationRow(shift: bestShift, onTap: onShift),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final MenuDay? menu;
  final VoidCallback onTap;
  const _MenuRow({required this.menu, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasMenu = menu != null;
    final subtitle = hasMenu
        ? '${menu!.entrada} · ${menu!.segundo} · ${menu!.bebida}'
        : 'Sin menú publicado aún';

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.restaurant_menu_rounded,
                  size: 20, color: Color(0xFF16A34A)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Menú de hoy',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: HomeScreen._dark)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10, color: HomeScreen._muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Text('Ver →',
                style: TextStyle(
                    fontSize: 10,
                    color: HomeScreen._green,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _ShiftRationRow extends StatelessWidget {
  final ShiftStatus? shift;
  final VoidCallback onTap;
  const _ShiftRationRow({required this.shift, required this.onTap});

  // Calcula el porcentaje de raciones restantes
  double _rationPercent(ShiftStatus s) {
    final total = s.availableSlots + s.occupiedSlots;
    if (total == 0) return 0;
    return s.availableSlots / total;
  }

  _RationTheme _theme(double pct) {
    if (pct <= 0) {
      return _RationTheme(
        iconBg: const Color(0xFFF3F4F6),
        iconColor: const Color(0xFF9CA3AF),
        icon: Icons.sentiment_dissatisfied_rounded,
        barColor: const Color(0xFFE5E7EB),
        badgeText: 'Sin raciones',
        badgeBg: const Color(0xFFF3F4F6),
        badgeText2Color: const Color(0xFF6B7280),
        emoji: '😔',
        showActionButton: false,
        rowBg: Colors.transparent,
      );
    } else if (pct > 0.6) {
      return _RationTheme(
        iconBg: const Color(0xFFDCFCE7),
        iconColor: const Color(0xFF16A34A),
        icon: Icons.check_circle_rounded,
        barColor: const Color(0xFF16A34A),
        badgeText: 'Libre',
        badgeBg: const Color(0xFFDCFCE7),
        badgeText2Color: const Color(0xFF15803D),
        emoji: '🍽️',
        showActionButton: false,
        rowBg: Colors.transparent,
      );
    } else if (pct > 0.3) {
      return _RationTheme(
        iconBg: const Color(0xFFFEF3C7),
        iconColor: const Color(0xFFD97706),
        icon: Icons.warning_amber_rounded,
        barColor: const Color(0xFFD97706),
        badgeText: 'Llenándose',
        badgeBg: const Color(0xFFFEF3C7),
        badgeText2Color: const Color(0xFF92400E),
        emoji: '⚡',
        showActionButton: false,
        rowBg: Colors.transparent,
      );
    } else {
      return _RationTheme(
        iconBg: const Color(0xFFFEF2F2),
        iconColor: const Color(0xFFDC2626),
        icon: Icons.local_fire_department_rounded,
        barColor: const Color(0xFFDC2626),
        badgeText: '¡Casi lleno!',
        badgeBg: const Color(0xFFFEF2F2),
        badgeText2Color: const Color(0xFFDC2626),
        emoji: '🔥',
        showActionButton: true,
        rowBg: const Color(0xFFFFF5F5),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (shift == null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.schedule_rounded,
                  size: 20, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Turnos', style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900,
                      color: HomeScreen._dark)),
                  SizedBox(height: 2),
                  Text('Cargando información...',
                      style: TextStyle(
                          fontSize: 10, color: HomeScreen._muted)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final pct = _rationPercent(shift!);
    final t = _theme(pct);
    final available = shift!.availableSlots;
    final rationText = pct <= 0
        ? 'Agotado'
        : pct < 0.3
        ? '¡Solo $available!'
        : '$available raciones';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: t.rowBg,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                  color: t.iconBg,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(t.icon, size: 20, color: t.iconColor),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${shift!.name} · ${shift!.timeRange}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: HomeScreen._dark),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(t.emoji,
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0.0, 1.0),
                            minHeight: 5,
                            backgroundColor: const Color(0xFFF3F4F6),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                t.barColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(rationText,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: t.iconColor)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (t.showActionButton)
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded,
                          size: 13, color: Colors.white),
                      SizedBox(width: 2),
                      Text('Ya',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: t.badgeBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: t.iconColor.withValues(alpha: .3)),
                ),
                child: Text(t.badgeText,
                    style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: t.badgeText2Color)),
              ),
          ],
        ),
      ),
    );
  }
}

class _RationTheme {
  final Color iconBg;
  final Color iconColor;
  final IconData icon;
  final Color barColor;
  final String badgeText;
  final Color badgeBg;
  final Color badgeText2Color;
  final String emoji;
  final bool showActionButton;
  final Color rowBg;

  const _RationTheme({
    required this.iconBg,
    required this.iconColor,
    required this.icon,
    required this.barColor,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeText2Color,
    required this.emoji,
    required this.showActionButton,
    required this.rowBg,
  });
}

// ─────────────────────────────────────────────────────────────
// COMMUNITY CARD
// ─────────────────────────────────────────────────────────────

class _CommunityCard extends StatelessWidget {
  final VoidCallback onTap;
  const _CommunityCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF3F4F6)),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE7F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.groups_rounded,
                      size: 20, color: Color(0xFFDB2777)),
                ),
                Positioned(
                  top: -4, right: -4,
                  child: Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDB2777),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Center(
                      child: Text('3',
                          style: TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Comunidad',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: HomeScreen._dark)),
                  SizedBox(height: 2),
                  Text('3 novedades nuevas para ti',
                      style: TextStyle(
                          fontSize: 10, color: Color(0xFFDB2777))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFDB2777),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Nuevo',
                  style: TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// MORE GRID — alertas y soporte
// ─────────────────────────────────────────────────────────────

class _MoreGrid extends StatelessWidget {
  final VoidCallback onAlertas;
  final VoidCallback onSoporte;
  const _MoreGrid({required this.onAlertas, required this.onSoporte});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onAlertas,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3F4F6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                        Icons.notifications_active_rounded,
                        size: 16, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 9),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Alertas',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: HomeScreen._dark)),
                      Text('2 nuevas',
                          style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF2563EB))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: onSoporte,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3F4F6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.headphones_rounded,
                        size: 16, color: HomeScreen._muted),
                  ),
                  const SizedBox(width: 9),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Soporte',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: HomeScreen._dark)),
                      Text('¿Ayuda?',
                          style: TextStyle(
                              fontSize: 9,
                              color: HomeScreen._muted)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SKELETON LOADING
// ─────────────────────────────────────────────────────────────

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        children: [
          const SizedBox(height: 54),
          _Skeleton(height: 54, radius: 14),
          const SizedBox(height: 12),
          _Skeleton(height: 60, radius: 16),
          const SizedBox(height: 16),
          _Skeleton(height: 110, radius: 16),
          const SizedBox(height: 16),
          _Skeleton(height: 70, radius: 16),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Skeleton(height: 58, radius: 14)),
              const SizedBox(width: 8),
              Expanded(child: _Skeleton(height: 58, radius: 14)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  final double height;
  final double radius;
  const _Skeleton({required this.height, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .035),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }
}