import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/menu_day.dart';

class TodayMenuDetailCard extends StatelessWidget {
  final MenuDay menu;
  const TodayMenuDetailCard({super.key, required this.menu});

  @override
  Widget build(BuildContext context) => LukeoCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Destacado de hoy', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
          const SizedBox(height: 8),
          Text(menu.segundo, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
          const SizedBox(height: 6),
          Text('${menu.entrada} · ${menu.bebida}'),
        ]),
      );
}
