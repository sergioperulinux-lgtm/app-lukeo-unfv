// lib/core/widgets/lukeo_back_button.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LukeoBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? fallbackRoute;

  const LukeoBackButton({
    super.key,
    this.onPressed,
    this.fallbackRoute,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ??
              () {
            if (context.canPop()) {
              context.pop();
              return;
            }
            if (fallbackRoute != null) {
              context.go(fallbackRoute!);
            }
          },
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Color(0xFF111827),
          ),
        ),
      ),
    );
  }
}