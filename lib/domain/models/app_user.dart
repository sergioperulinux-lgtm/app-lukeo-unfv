// lib/domain/models/app_user.dart

class AppUser {
  final String studentCode;
  final String dni;
  final String anexo;
  final String alias;
  final int avatarId;
  final String? avatarUrl;
  final bool notificationsEnabled;
  final bool hasCompletedOnboarding;

  // Campos enriquecidos desde el sitio UNFV
  final String? fullName;   // RIVERA MADRID, SERGIO SIMON
  final String? faculty;    // INGENIERÍA INDUSTRIAL Y DE SISTEMAS
  final String? school;     // INGENIERÍA DE SISTEMAS
  final String? predio;     // LOCAL SL07

  const AppUser({
    required this.studentCode,
    required this.dni,
    required this.anexo,
    required this.alias,
    required this.avatarId,
    this.avatarUrl,
    required this.notificationsEnabled,
    required this.hasCompletedOnboarding,
    this.fullName,
    this.faculty,
    this.school,
    this.predio,
  });

  /// Nombre formateado: "RIVERA MADRID, SERGIO SIMON" → "Rivera Madrid, Sergio Simon"
  String get displayName {
    final name = fullName?.trim();
    if (name == null || name.isEmpty) return alias;
    return name
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Predio formateado: "LOCAL SL07" → "Local SL07"
  String get predioFormatted {
    final p = predio?.trim();
    if (p == null || p.isEmpty) return anexo;
    return p
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  AppUser copyWith({
    String? studentCode,
    String? dni,
    String? anexo,
    String? alias,
    int? avatarId,
    String? avatarUrl,
    bool? notificationsEnabled,
    bool? hasCompletedOnboarding,
    String? fullName,
    String? faculty,
    String? school,
    String? predio,
  }) {
    return AppUser(
      studentCode: studentCode ?? this.studentCode,
      dni: dni ?? this.dni,
      anexo: anexo ?? this.anexo,
      alias: alias ?? this.alias,
      avatarId: avatarId ?? this.avatarId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      notificationsEnabled:
      notificationsEnabled ?? this.notificationsEnabled,
      hasCompletedOnboarding:
      hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      fullName: fullName ?? this.fullName,
      faculty: faculty ?? this.faculty,
      school: school ?? this.school,
      predio: predio ?? this.predio,
    );
  }
}