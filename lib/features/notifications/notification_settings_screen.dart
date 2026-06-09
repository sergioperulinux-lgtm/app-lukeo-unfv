// lib/features/notifications/notification_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';
import '../../core/widgets/lukeo_app_bar.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import '../../core/widgets/lukeo_error_view.dart';
import '../../core/widgets/lukeo_loading.dart';
import '../../domain/models/notification_preference.dart';
import 'notification_controller.dart';
import 'widgets/notification_permission_card.dart';
import 'widgets/notification_toggle_tile.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  static const _primary = Color(0xFFF07613);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state      = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);
    final isDark     = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const LukeoAppBar(title: 'Alertas'),
      bottomNavigationBar: const LukeoBottomNav(index: 3),
      body: _buildBody(context, ref, state, controller, isDark),
    );
  }

  Widget _buildBody(
      BuildContext context,
      WidgetRef ref,
      NotificationState state,
      NotificationController controller,
      bool isDark,
      ) {
    if (state.loading) return const LukeoLoading(text: 'Cargando alertas...');

    if (state.error != null &&
        state.preference == const NotificationPreference()) {
      return LukeoErrorView(
        title: 'No se pudo cargar las alertas',
        message: state.error!,
        onRetry: () => ref.read(notificationControllerProvider.notifier).load(),
      );
    }

    final p       = state.preference;
    final saving  = state.saving;
    final cardBg  = isDark ? const Color(0xFF1C1C1F) : Colors.white;
    final border  = isDark ? const Color(0xFF2A2A2D) : const Color(0xFFF3F4F6);
    final textColor = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF18181B);
    final subColor  = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // ── Permisos ─────────────────────────────────────────
        NotificationPermissionCard(
          onRequest: () async {
            final ok = await controller.requestPermission();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok
                  ? 'Permisos de notificación activados.'
                  : 'No se pudo activar el permiso.'),
            ));
          },
          onTest: () async {
            final ok = await controller.test();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok
                  ? 'Notificación de prueba enviada.'
                  : 'No se pudo enviar la notificación de prueba.'),
            ));
          },
        ),
        const SizedBox(height: 18),

        // ── Sección: Servicios del comedor ───────────────────
        _SectionLabel(text: 'SERVICIOS DEL COMEDOR', isDark: isDark),
        const SizedBox(height: 8),
        _GroupCard(
          isDark: isDark,
          cardBg: cardBg,
          border: border,
          children: [
            _ToggleRow(
              emoji: '🌅',
              title: 'Desayuno',
              subtitle: 'Aviso a las 06:45am — el comedor abre',
              value: p.desayunoEnabled,
              iconBg: const Color(0xFF052E16),
              iconColor: const Color(0xFF4ADE80),
              saving: saving,
              isDark: isDark,
              textColor: textColor,
              subColor: subColor,
              onChanged: (v) => _save(context, controller,
                  p.copyWith(desayunoEnabled: v)),
            ),
            _Divider(isDark: isDark),
            _ToggleRow(
              emoji: '⚡',
              title: 'Reserva almuerzo',
              subtitle: 'Aviso a las 07:45am — reservas abren en 15 min',
              value: p.reservaEnabled,
              iconBg: const Color(0xFF3A1F0A),
              iconColor: const Color(0xFFFB923C),
              saving: saving,
              isDark: isDark,
              textColor: textColor,
              subColor: subColor,
              onChanged: (v) => _save(context, controller,
                  p.copyWith(reservaEnabled: v)),
            ),
            _Divider(isDark: isDark),
            _ToggleRow(
              emoji: '🍽️',
              title: 'Recordatorio almuerzo',
              subtitle: 'Aviso 30min antes de tu turno (si reservaste)',
              value: p.almuerzoEnabled,
              iconBg: const Color(0xFF1C1506),
              iconColor: const Color(0xFFFBBF24),
              saving: saving,
              isDark: isDark,
              textColor: textColor,
              subColor: subColor,
              onChanged: (v) => _save(context, controller,
                  p.copyWith(almuerzoEnabled: v)),
            ),
            _Divider(isDark: isDark),
            _ToggleRow(
              emoji: '🌙',
              title: 'Cena',
              subtitle: 'Aviso a las 04:45pm — la cena abre a las 5pm',
              value: p.cenaEnabled,
              iconBg: const Color(0xFF0C0A1E),
              iconColor: const Color(0xFFA78BFA),
              saving: saving,
              isDark: isDark,
              textColor: textColor,
              subColor: subColor,
              onChanged: (v) => _save(context, controller,
                  p.copyWith(cenaEnabled: v)),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // ── Sección: General ─────────────────────────────────
        _SectionLabel(text: 'GENERAL', isDark: isDark),
        const SizedBox(height: 8),
        _GroupCard(
          isDark: isDark,
          cardBg: cardBg,
          border: border,
          children: [
            _ToggleRow(
              emoji: '📅',
              title: 'Solo lunes a viernes',
              subtitle: 'No enviar alertas en fines de semana',
              value: p.mondayToFridayOnly,
              iconBg: isDark ? const Color(0xFF1C1C1F) : const Color(0xFFF3F4F6),
              iconColor: const Color(0xFF6B7280),
              saving: saving,
              isDark: isDark,
              textColor: textColor,
              subColor: subColor,
              onChanged: (v) => _save(context, controller,
                  p.copyWith(mondayToFridayOnly: v)),
            ),
          ],
        ),

        if (saving) ...[
          const SizedBox(height: 16),
          const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFF07613),
              strokeWidth: 2,
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _save(
      BuildContext context,
      NotificationController controller,
      NotificationPreference preference,
      ) async {
    final ok = await controller.update(preference);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? 'Alertas guardadas.'
          : 'No se pudo guardar las alertas.'),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ));
  }
}

// ─────────────────────────────────────────────────────────────
// WIDGETS INTERNOS
// ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionLabel({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9CA3AF),
            letterSpacing: 0.6));
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  final Color cardBg;
  final Color border;
  const _GroupCard({
    required this.children,
    required this.isDark,
    required this.cardBg,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 14,
      endIndent: 14,
      color: isDark ? const Color(0xFF2A2A2D) : const Color(0xFFF3F4F6),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool value;
  final Color iconBg;
  final Color iconColor;
  final bool saving;
  final bool isDark;
  final Color textColor;
  final Color subColor;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.iconBg,
    required this.iconColor,
    required this.saving,
    required this.isDark,
    required this.textColor,
    required this.subColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                Text(subtitle,
                    style: TextStyle(fontSize: 10, color: subColor)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: saving ? null : onChanged,
            activeColor: const Color(0xFFF07613),
          ),
        ],
      ),
    );
  }
}