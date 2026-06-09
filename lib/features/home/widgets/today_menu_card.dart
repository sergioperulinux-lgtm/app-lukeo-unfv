import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/menu_day.dart';

class TodayMenuCard extends StatelessWidget {
  final MenuDay? menu;
  final String anexo;
  const TodayMenuCard({super.key, required this.menu, required this.anexo});

  @override
  Widget build(BuildContext context) => LukeoCard(
        onTap: () => context.go(AppRoutes.menu),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [Icon(Icons.restaurant_menu), SizedBox(width: 8), Text('Menú de hoy', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17))]),
          const SizedBox(height: 8),
          Text('Anexo: $anexo'),
          const SizedBox(height: 10),
          Text(menu == null ? 'Menú aún no publicado' : '${menu!.segundo}\n${menu!.entrada} · ${menu!.bebida}', style: const TextStyle(height: 1.35)),
          const SizedBox(height: 8),
          const Text('Ver menú semanal >', style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
      );
}
