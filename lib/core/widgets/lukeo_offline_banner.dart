import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LukeoOfflineBanner extends StatelessWidget {
  final bool isOffline;
  const LukeoOfflineBanner({super.key, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.warning.withValues(alpha: .22),
      child: const Row(children: [
        Icon(Icons.wifi_off, size: 18),
        SizedBox(width: 8),
        Expanded(child: Text('Estás sin conexión. Mostramos la última información disponible.', style: TextStyle(fontSize: 12))),
      ]),
    );
  }
}
