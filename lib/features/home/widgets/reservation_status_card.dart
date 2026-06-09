import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/time_helper.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/reservation_status.dart';

class ReservationStatusCard extends StatelessWidget {
  final ReservationStatus? status;
  const ReservationStatusCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) => LukeoCard(
        onTap: () => context.go(AppRoutes.reservation),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .12), shape: BoxShape.circle), child: const Icon(Icons.timer, color: AppColors.primary)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Estado de reserva', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            const SizedBox(height: 4),
            Text(status?.message ?? 'Calculando horario...'),
            if ((status?.timeLeft ?? Duration.zero) > Duration.zero) Text(TimeHelper.duration(status!.timeLeft), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ])),
          const Icon(Icons.chevron_right),
        ]),
      );
}
