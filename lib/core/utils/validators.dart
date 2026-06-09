class Validators {
  static String? studentCode(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa tu código de alumno';
    if (v.length < 6) return 'El código parece muy corto';
    return null;
  }

  static String? dni(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa tu DNI';
    if (!RegExp(r'^\d{8}$').hasMatch(v)) return 'El DNI debe tener 8 dígitos';
    return null;
  }

  static String? alias(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa un alias';
    if (v.length < 3) return 'El alias debe tener mínimo 3 caracteres';
    return null;
  }
}
