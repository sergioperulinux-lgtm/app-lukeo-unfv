// lib/core/widgets/lukeo_loading.dart

import 'package:flutter/material.dart';

class LukeoLoading extends StatelessWidget {
  final String text;

  const LukeoLoading({super.key, this.text = 'Cargando...'});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
    isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFFF07613),
            strokeWidth: 2.5,
          ),
          const SizedBox(height: 14),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}