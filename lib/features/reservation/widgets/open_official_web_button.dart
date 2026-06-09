import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_button.dart';

class OpenOfficialWebButton extends StatelessWidget {
  final VoidCallback onPressed;
  const OpenOfficialWebButton({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) => LukeoButton(text: 'Abrir web oficial', icon: Icons.open_in_new, onPressed: onPressed);
}
