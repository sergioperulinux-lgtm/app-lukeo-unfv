import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lukeo_card.dart';
import '../../../domain/models/app_user.dart';

class StudentCredentialsCard extends StatelessWidget {
  final AppUser? user;
  const StudentCredentialsCard({super.key, required this.user});
  @override
  Widget build(BuildContext context) => LukeoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tus datos', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 8),
        Text('Código: ${user?.studentCode ?? '-'}'),
        Text('DNI: ${Formatters.hideDni(user?.dni ?? '')}'),
      ]));
}
