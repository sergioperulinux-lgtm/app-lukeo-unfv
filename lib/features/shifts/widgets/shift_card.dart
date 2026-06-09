// lib/features/shifts/widgets/shift_card.dart

import 'package:flutter/material.dart';
import '../../../domain/models/shift_status.dart';

class ShiftCard extends StatelessWidget {
  final ShiftStatus shift;
  const ShiftCard({super.key, required this.shift});

  double get _pct {
    final total = shift.availableSlots + shift.occupiedSlots;
    if (total == 0) return 0;
    return shift.availableSlots / total;
  }

  Color get _barColor {
    if (_pct <= 0) return const Color(0xFF9CA3AF);
    if (_pct > 0.6) return const Color(0xFF16A34A);
    if (_pct > 0.3) return const Color(0xFFD97706);
    return const Color(0xFFDC2626);
  }

  String get _statusText {
    if (_pct <= 0) return 'Agotado 😔';
    if (_pct > 0.6) return 'Disponible 🍽️';
    if (_pct > 0.3) return 'Llenándose ⚡';
    return '¡Casi lleno! 🔥';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1C1C1F) : Colors.white;
    final border = isDark
        ? const Color(0xFF2A2A2D)
        : const Color(0xFFF3F4F6);
    final titleColor =
    isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final subColor =
    isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _barColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.schedule_rounded,
              size: 22,
              color: _barColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shift.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shift.timeRange,
                  style: TextStyle(fontSize: 11, color: subColor),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: _pct.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: isDark
                              ? const Color(0xFF2A2A2D)
                              : const Color(0xFFF3F4F6),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              _barColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${shift.availableSlots} disp.',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _barColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _barColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _statusText,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: _barColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}