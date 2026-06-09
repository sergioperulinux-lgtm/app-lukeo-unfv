import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/menu_day.dart';

class MenuDayCard extends StatelessWidget {
  final MenuDay day;
  const MenuDayCard({super.key, required this.day});

  @override
  Widget build(BuildContext context) => LukeoCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(day.dayName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 8),
          Text('Entrada: ${day.entrada}'),
          Text('Segundo: ${day.segundo}'),
          Text('Bebida: ${day.bebida}'),
          if (day.postre != null) Text('Postre: ${day.postre}'),
        ]),
      );
}
