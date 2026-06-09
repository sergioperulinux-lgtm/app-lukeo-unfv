import 'package:flutter/material.dart';

class LukeoRetryButton extends StatelessWidget {
  final VoidCallback onPressed;
  const LukeoRetryButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton.icon(onPressed: onPressed, icon: const Icon(Icons.refresh), label: const Text('Reintentar'));
}
