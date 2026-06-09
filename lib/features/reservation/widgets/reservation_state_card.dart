import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/reservation_status.dart';

class ReservationStateCard extends StatelessWidget {
  final ReservationStatus? status;
  const ReservationStateCard({super.key, required this.status});
  @override
  Widget build(BuildContext context) => LukeoCard(child: Text(status?.message ?? 'Verificando estado de reserva...', style: const TextStyle(fontWeight: FontWeight.w700)));
}
