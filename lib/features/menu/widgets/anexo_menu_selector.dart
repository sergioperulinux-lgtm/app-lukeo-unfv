import 'package:flutter/material.dart';

import '../../onboarding/widgets/anexo_dropdown.dart';

class AnexoMenuSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const AnexoMenuSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnexoDropdown(
      value: value,
      onChanged: onChanged,
    );
  }
}