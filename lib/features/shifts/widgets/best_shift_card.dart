// lib/features/shifts/widgets/best_shift_card.dart

import 'package:flutter/material.dart';
import '../../../domain/models/shift_status.dart';

class BestShiftCard extends StatelessWidget {
  final List<ShiftStatus> shifts;
  const BestShiftCard({super.key, required this.shifts});

  ShiftStatus? get _best {
    if (shifts.isEmpty) return null;
    return shifts.reduce((a, b) =>
    a.availableSlots >= b.availableSlots ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final best = _best;
    final hasSlots = (best?.availableSlots ?? 0) > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF07613).withValues(alpha: .2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.bolt_rounded,
              size: 24,
              color: Color(0xFFF07613),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mejor turno disponible',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  best == null
                      ? 'Sin turnos publicados'
                      : !hasSlots
                      ? 'Todos agotados 😔'
                      : '${best.name} · ${best.timeRange}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                if (best != null && hasSlots) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${best.availableSlots} raciones disponibles',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}