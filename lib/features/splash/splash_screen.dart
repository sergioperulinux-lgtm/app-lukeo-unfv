import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('LUKEO', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
            SizedBox(height: 18),
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 14),
            Text('Preparando tu reserva...', style: TextStyle(color: Colors.white70)),
          ]),
        ),
      );
}
