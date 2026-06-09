import 'package:flutter/material.dart';
import '../../../core/utils/time_helper.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/reservation_status.dart';

class CountdownCard extends StatelessWidget {
  final ReservationStatus? status;
  const CountdownCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) => LukeoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Cuenta regresiva', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        Text(status?.timeLeft == Duration.zero ? '--:--:--' : TimeHelper.duration(status?.timeLeft ?? Duration.zero), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
      ]));
}
