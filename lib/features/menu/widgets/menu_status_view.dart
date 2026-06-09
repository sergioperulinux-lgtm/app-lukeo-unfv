import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_empty_state.dart';
import '../../../domain/models/menu_status.dart';

class MenuStatusView extends StatelessWidget {
  final MenuStatus status;
  final String? message;
  const MenuStatusView({super.key, required this.status, this.message});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MenuStatus.notPublished:
        return const LukeoEmptyState(title: 'Menú no publicado', message: 'Te avisaremos cuando el menú esté disponible.');
      case MenuStatus.empty:
        return const LukeoEmptyState(title: 'Sin menú', message: 'No hay menú para este anexo.');
      case MenuStatus.error:
        return LukeoEmptyState(title: 'No pudimos cargar el menú', message: message ?? 'Intenta nuevamente.');
      default:
        return const SizedBox.shrink();
    }
  }
}
