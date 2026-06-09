import 'package:flutter/material.dart';

class LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;
  const LogoutButton({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(onPressed: onPressed, icon: const Icon(Icons.logout), label: const Text('Cerrar sesión'));
}
