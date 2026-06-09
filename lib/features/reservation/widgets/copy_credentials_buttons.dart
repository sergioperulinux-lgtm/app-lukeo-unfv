import 'package:flutter/material.dart';

class CopyCredentialsButtons extends StatelessWidget {
  final VoidCallback onCopyCode;
  final VoidCallback onCopyDni;
  const CopyCredentialsButtons({super.key, required this.onCopyCode, required this.onCopyDni});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: onCopyCode, icon: const Icon(Icons.copy), label: const Text('Copiar código'))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton.icon(onPressed: onCopyDni, icon: const Icon(Icons.copy), label: const Text('Copiar DNI'))),
      ]);
}
