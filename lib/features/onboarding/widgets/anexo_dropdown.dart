import 'package:flutter/material.dart';

class AnexoDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final List<String> items;
  final String labelText;

  const AnexoDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.items = const [
      'Ingeniería',
      'Salud',
      'Derecho',
      'Administración',
    ],
    this.labelText = 'Anexo',
  });

  @override
  Widget build(BuildContext context) {
    final currentValue = items.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      initialValue: currentValue,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: const Icon(Icons.location_on_outlined),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }
}