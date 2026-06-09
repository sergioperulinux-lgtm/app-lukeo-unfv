// lib/domain/models/menu_day.dart

class MenuComida {
  // Desayuno
  final String? bebidaCaliente; // "Avena con leche"
  final String? pan;            // "2 panes con mantequilla"
  // Almuerzo
  final String? entrada;        // "Sopa de verduras"
  final String? segundo;        // "Arroz con pollo"
  final String? refresco;       // "Maracuyá"
  final String? frutaPostre;    // "Naranja / Mazamorra"
  // Cena
  final String? cenaSegundo;    // "Tallarines rojos"
  final String? cenaFruta;      // "Uva"
  final String? cenaRefresco;   // "Limonada"
  // Fruta compartida (desayuno)
  final String? fruta;

  const MenuComida({
    this.bebidaCaliente,
    this.pan,
    this.entrada,
    this.segundo,
    this.refresco,
    this.frutaPostre,
    this.cenaSegundo,
    this.cenaFruta,
    this.cenaRefresco,
    this.fruta,
  });

  bool get isEmpty =>
      bebidaCaliente == null &&
          pan == null &&
          entrada == null &&
          segundo == null &&
          refresco == null &&
          frutaPostre == null &&
          cenaSegundo == null &&
          cenaFruta == null &&
          cenaRefresco == null &&
          fruta == null;

  // Línea resumida para mostrar en home y notificaciones
  String get resumen {
    final parts = <String>[];
    if (segundo != null) parts.add(segundo!);
    if (cenaSegundo != null) parts.add(cenaSegundo!);
    if (entrada != null && parts.isEmpty) parts.add(entrada!);
    if (bebidaCaliente != null && parts.isEmpty) parts.add(bebidaCaliente!);
    return parts.join(' + ');
  }

  factory MenuComida.fromDesayunoJson(Map<String, dynamic>? json) {
    if (json == null) return const MenuComida();
    return MenuComida(
      bebidaCaliente: json['bebida_caliente']?.toString(),
      pan: json['pan']?.toString(),
      fruta: json['fruta']?.toString(),
    );
  }

  factory MenuComida.fromAlmuerzoJson(Map<String, dynamic>? json) {
    if (json == null) return const MenuComida();
    return MenuComida(
      entrada: json['entrada']?.toString(),
      segundo: json['segundo']?.toString(),
      refresco: json['refresco']?.toString(),
      frutaPostre: json['fruta_postre']?.toString(),
    );
  }

  factory MenuComida.fromCenaJson(Map<String, dynamic>? json) {
    if (json == null) return const MenuComida();
    return MenuComida(
      cenaSegundo: json['segundo']?.toString(),
      cenaFruta: json['fruta']?.toString(),
      cenaRefresco: json['refresco']?.toString(),
    );
  }
}

class MenuDay {
  final DateTime date;
  final String dayName;    // "Lunes", "Martes", etc.
  final String dayKey;     // "lun", "mar", etc.
  final MenuComida desayuno;
  final MenuComida almuerzo;
  final MenuComida cena;
  final bool available;

  // Campos legacy para compatibilidad con código existente
  String get entrada    => almuerzo.entrada    ?? desayuno.bebidaCaliente ?? '';
  String get segundo    => almuerzo.segundo    ?? cena.cenaSegundo        ?? '';
  String get bebida     => almuerzo.refresco   ?? cena.cenaRefresco       ?? '';
  String? get postre    => almuerzo.frutaPostre;

  const MenuDay({
    required this.date,
    required this.dayName,
    required this.dayKey,
    required this.desayuno,
    required this.almuerzo,
    required this.cena,
    this.available = true,
  });

  factory MenuDay.fromJson(Map<String, dynamic> json) {
    final dateStr = json['fecha']?.toString() ?? json['date']?.toString() ?? '';

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(dateStr);
    } catch (_) {
      parsedDate = DateTime.now();
    }

    final dow = parsedDate.weekday; // 1=lun .. 5=vie
    const dayNames = ['', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'];
    const dayKeys  = ['', 'lun',   'mar',    'mie',       'jue',    'vie'];

    return MenuDay(
      date: parsedDate,
      dayName: dayNames[dow <= 5 ? dow : 0],
      dayKey:  dayKeys[dow <= 5 ? dow : 0],
      desayuno: MenuComida.fromDesayunoJson(
          json['desayuno'] is Map
              ? Map<String, dynamic>.from(json['desayuno'])
              : null),
      almuerzo: MenuComida.fromAlmuerzoJson(
          json['almuerzo'] is Map
              ? Map<String, dynamic>.from(json['almuerzo'])
              : null),
      cena: MenuComida.fromCenaJson(
          json['cena'] is Map
              ? Map<String, dynamic>.from(json['cena'])
              : null),
      available: json['available'] != false,
    );
  }
}