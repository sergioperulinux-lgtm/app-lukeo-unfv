import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_card.dart';

class NotificationPermissionCard extends StatelessWidget {
  final VoidCallback onRequest;
  final VoidCallback onTest;
  const NotificationPermissionCard({super.key, required this.onRequest, required this.onTest});
  @override
  Widget build(BuildContext context) => LukeoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Permisos de notificación', style: TextStyle(fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    const Text('Activa las alertas para avisarte antes de la reserva y mostrarte el menú.'),
    const SizedBox(height: 12),
    Row(children: [Expanded(child: OutlinedButton(onPressed: onRequest, child: const Text('Activar'))), const SizedBox(width: 8), Expanded(child: OutlinedButton(onPressed: onTest, child: const Text('Probar')))]),
  ]));
}
