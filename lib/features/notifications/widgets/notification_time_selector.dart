import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_card.dart';

class NotificationTimeSelector extends StatelessWidget {
  final int hour;
  final int minute;
  const NotificationTimeSelector({super.key, required this.hour, required this.minute});
  @override
  Widget build(BuildContext context) => LukeoCard(child: Row(children: [const Icon(Icons.access_time), const SizedBox(width: 10), Text('Menú del día: ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} a. m.') ]));
}
