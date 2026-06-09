// lib/domain/models/notification_preference.dart

class NotificationPreference {
  // Toggles originales
  final bool menuAlertEnabled;
  final bool reservationAlertEnabled;
  final int  menuAlertHour;
  final int  menuAlertMinute;
  final int  reservationMinutesBefore;
  final bool mondayToFridayOnly;

  // Nuevos 4 toggles alineados con Supabase
  final bool desayunoEnabled;  // Push 06:45 — el comedor abre
  final bool reservaEnabled;   // Push 07:45 — reservas abren en 15 min
  final bool almuerzoEnabled;  // Push 30min antes del turno (solo si reservó)
  final bool cenaEnabled;      // Push 16:45 — la cena abre a las 5pm

  const NotificationPreference({
    this.menuAlertEnabled        = true,
    this.reservationAlertEnabled = true,
    this.menuAlertHour           = 7,
    this.menuAlertMinute         = 30,
    this.reservationMinutesBefore = 10,
    this.mondayToFridayOnly      = true,
    this.desayunoEnabled         = true,
    this.reservaEnabled          = true,
    this.almuerzoEnabled         = true,
    this.cenaEnabled             = true,
  });

  NotificationPreference copyWith({
    bool? menuAlertEnabled,
    bool? reservationAlertEnabled,
    int?  menuAlertHour,
    int?  menuAlertMinute,
    int?  reservationMinutesBefore,
    bool? mondayToFridayOnly,
    bool? desayunoEnabled,
    bool? reservaEnabled,
    bool? almuerzoEnabled,
    bool? cenaEnabled,
  }) {
    return NotificationPreference(
      menuAlertEnabled:         menuAlertEnabled         ?? this.menuAlertEnabled,
      reservationAlertEnabled:  reservationAlertEnabled  ?? this.reservationAlertEnabled,
      menuAlertHour:            menuAlertHour            ?? this.menuAlertHour,
      menuAlertMinute:          menuAlertMinute          ?? this.menuAlertMinute,
      reservationMinutesBefore: reservationMinutesBefore ?? this.reservationMinutesBefore,
      mondayToFridayOnly:       mondayToFridayOnly       ?? this.mondayToFridayOnly,
      desayunoEnabled:          desayunoEnabled          ?? this.desayunoEnabled,
      reservaEnabled:           reservaEnabled           ?? this.reservaEnabled,
      almuerzoEnabled:          almuerzoEnabled          ?? this.almuerzoEnabled,
      cenaEnabled:              cenaEnabled              ?? this.cenaEnabled,
    );
  }

  factory NotificationPreference.fromMap(Map<String, dynamic> map) {
    return NotificationPreference(
      menuAlertEnabled:         map['menu_alert_enabled']         == true,
      reservationAlertEnabled:  map['reservation_alert_enabled']  == true,
      menuAlertHour:            _toInt(map['menu_alert_hour'],           fallback: 7),
      menuAlertMinute:          _toInt(map['menu_alert_minute'],         fallback: 30),
      reservationMinutesBefore: _toInt(map['reservation_minutes_before'], fallback: 10),
      mondayToFridayOnly:       map['monday_to_friday_only']      != false,
      // Nuevos campos — DEFAULT true si null (columnas tienen DEFAULT TRUE en Supabase)
      desayunoEnabled:  map['desayuno_enabled'] != false,
      reservaEnabled:   map['reserva_enabled']  != false,
      almuerzoEnabled:  map['almuerzo_enabled'] != false,
      cenaEnabled:      map['cena_enabled']     != false,
    );
  }

  Map<String, dynamic> toRpcParams({required String studentCode}) {
    return {
      'p_student_code':               studentCode,
      'p_menu_alert_enabled':         menuAlertEnabled,
      'p_reservation_alert_enabled':  reservationAlertEnabled,
      'p_menu_alert_hour':            menuAlertHour,
      'p_menu_alert_minute':          menuAlertMinute,
      'p_reservation_minutes_before': reservationMinutesBefore,
      'p_monday_to_friday_only':      mondayToFridayOnly,
      'p_desayuno_enabled':           desayunoEnabled,
      'p_reserva_enabled':            reservaEnabled,
      'p_almuerzo_enabled':           almuerzoEnabled,
      'p_cena_enabled':               cenaEnabled,
    };
  }

  static int _toInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}