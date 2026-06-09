import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Reservar rápido', Icons.flash_on, AppRoutes.reservation),
      ('Menú semanal', Icons.restaurant, AppRoutes.menu),
      ('Estado de turnos', Icons.schedule, AppRoutes.shifts),
      ('Alertas', Icons.notifications, AppRoutes.notifications),
      ('Mi perfil', Icons.person, AppRoutes.profile),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.35),
      itemBuilder: (_, i) => InkWell(
        onTap: () => context.go(items[i].$3),
        borderRadius: BorderRadius.circular(22),
        child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)), padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(items[i].$2, color: AppColors.primary), const Spacer(), Text(items[i].$1, style: const TextStyle(fontWeight: FontWeight.w900))])),
      ),
    );
  }
}
