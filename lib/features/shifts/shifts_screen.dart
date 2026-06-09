import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';
import '../../core/widgets/lukeo_app_bar.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import '../../core/widgets/lukeo_empty_state.dart';
import '../../core/widgets/lukeo_error_view.dart';
import '../../core/widgets/lukeo_loading.dart';
import 'shifts_controller.dart';
import 'widgets/best_shift_card.dart';
import 'widgets/shift_card.dart';

class ShiftsScreen extends ConsumerWidget {
  const ShiftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(shiftsControllerProvider);

    return Scaffold(
      appBar: const LukeoAppBar(title: 'Estado de turnos'),
      bottomNavigationBar: const LukeoBottomNav(index: 1),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(
      BuildContext context,
      WidgetRef ref,
      ShiftsState state,
      ) {
    if (state.loading) {
      return const LukeoLoading();
    }

    if (state.error != null) {
      return LukeoErrorView(
        title: 'No se pudo cargar los turnos',
        message: state.error!,
        onRetry: () {
          ref.read(shiftsControllerProvider.notifier).refresh();
        },
      );
    }

    if (state.shifts.isEmpty) {
      return const LukeoEmptyState(
        title: 'Sin turnos publicados',
        message: 'Todavía no hay turnos disponibles para hoy.',
        icon: Icons.schedule_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: () {
        return ref.read(shiftsControllerProvider.notifier).refresh();
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Anexo: ${state.anexo}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          BestShiftCard(shifts: state.shifts),
          const SizedBox(height: 14),
          ...state.shifts.map(
                (shift) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ShiftCard(shift: shift),
            ),
          ),
        ],
      ),
    );
  }
}