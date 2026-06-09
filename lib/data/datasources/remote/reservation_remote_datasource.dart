import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../domain/models/reservation_status.dart';
import '../../supabase/supabase_client_provider.dart';

class ReservationRemoteDatasource {
  final SupabaseClient client;

  ReservationRemoteDatasource({
    SupabaseClient? client,
  }) : client = client ?? SupabaseClientProvider.client;

  final Map<String, _CachedReservationWindow> _memoryCache = {};

  Future<ReservationStatus> getStatus(
      DateTime now,
      String anexo,
      ) async {
    final safeAnexo = anexo.trim();
    final key = _cacheKey(
      anexo: safeAnexo,
      dayOfWeek: now.weekday,
    );

    try {
      final cached = _memoryCache[key];

      if (cached != null && !cached.isExpired) {
        return _buildStatusFromWindow(
          now: now,
          window: cached.window,
        );
      }

      final window = await _fetchWindow(
        anexo: safeAnexo,
        dayOfWeek: now.weekday,
      );

      _memoryCache[key] = _CachedReservationWindow(
        window: window,
        fetchedAt: DateTime.now(),
      );

      await _saveCache(
        key: key,
        window: window,
      );

      return _buildStatusFromWindow(
        now: now,
        window: window,
      );
    } catch (e) {
      debugPrint('❌ getReservationStatus error: $e');

      final memoryCached = _memoryCache[key];

      if (memoryCached != null) {
        debugPrint('⚠️ Usando reserva desde caché en memoria.');
        return _buildStatusFromWindow(
          now: now,
          window: memoryCached.window,
        );
      }

      final storedCached = await _readCache(key);

      if (storedCached != null) {
        debugPrint('⚠️ Usando reserva desde caché local.');
        return _buildStatusFromWindow(
          now: now,
          window: storedCached,
        );
      }

      return const ReservationStatus(
        type: ReservationStateType.error,
        timeLeft: Duration.zero,
        message:
        'No se pudo consultar el horario de reserva y no hay datos guardados sin conexión.',
      );
    }
  }

  Future<_ReservationWindowResponse> _fetchWindow({
    required String anexo,
    required int dayOfWeek,
  }) async {
    final response = await client.rpc(
      'app_get_reservation_window_by_anexo',
      params: {
        'p_anexo': anexo.trim(),
        'p_day_of_week': dayOfWeek,
      },
    );

    final map = _asMap(response);

    if (map['ok'] != true) {
      return _ReservationWindowResponse(
        hasWindow: false,
        message: map['message']?.toString() ?? 'No se pudo cargar reserva.',
      );
    }

    final hasWindow = map['has_window'] == true;

    if (!hasWindow) {
      return _ReservationWindowResponse(
        hasWindow: false,
        message: map['message']?.toString(),
      );
    }

    final start = _parseTime(map['start_time']?.toString());
    final end = _parseTime(map['end_time']?.toString());

    return _ReservationWindowResponse(
      hasWindow: true,
      openHour: start.hour,
      openMinute: start.minute,
      closeHour: end.hour,
      closeMinute: end.minute,
      message: map['notes']?.toString(),
    );
  }

  ReservationStatus _buildStatusFromWindow({
    required DateTime now,
    required _ReservationWindowResponse window,
  }) {
    if (now.weekday == DateTime.saturday ||
        now.weekday == DateTime.sunday) {
      return const ReservationStatus(
        type: ReservationStateType.weekend,
        timeLeft: Duration.zero,
        message: 'No hay reserva hoy. El comedor atiende de lunes a viernes.',
      );
    }

    if (!window.hasWindow) {
      return ReservationStatus(
        type: ReservationStateType.noService,
        timeLeft: Duration.zero,
        message: window.message ?? 'No hay reserva configurada para este día.',
      );
    }

    final open = DateTime(
      now.year,
      now.month,
      now.day,
      window.openHour,
      window.openMinute,
    );

    final close = DateTime(
      now.year,
      now.month,
      now.day,
      window.closeHour,
      window.closeMinute,
    );

    final endingLimit = close.subtract(
      const Duration(minutes: 5),
    );

    if (now.isBefore(open)) {
      return ReservationStatus(
        type: ReservationStateType.beforeOpen,
        timeLeft: open.difference(now),
        message:
        'La reserva aún no abre. Prepárate para las ${_formatHour(open)}.',
      );
    }

    if (!now.isBefore(open) && now.isBefore(endingLimit)) {
      return ReservationStatus(
        type: ReservationStateType.open,
        timeLeft: close.difference(now),
        message: '¡La reserva está abierta!',
      );
    }

    if (!now.isBefore(endingLimit) && now.isBefore(close)) {
      return ReservationStatus(
        type: ReservationStateType.endingSoon,
        timeLeft: close.difference(now),
        message: 'Últimos minutos para reservar.',
      );
    }

    return ReservationStatus(
      type: ReservationStateType.closed,
      timeLeft: Duration.zero,
      message: 'La reserva de hoy ya cerró a las ${_formatHour(close)}.',
    );
  }

  Future<void> _saveCache({
    required String key,
    required _ReservationWindowResponse window,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    final payload = {
      'cached_at': DateTime.now().toIso8601String(),
      'data': window.toMap(),
    };

    await preferences.setString(
      key,
      jsonEncode(payload),
    );
  }

  Future<_ReservationWindowResponse?> _readCache(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final payload = jsonDecode(raw);

      if (payload is! Map) {
        return null;
      }

      final data = payload['data'];

      if (data is Map<String, dynamic>) {
        return _ReservationWindowResponse.fromMap(data);
      }

      if (data is Map) {
        return _ReservationWindowResponse.fromMap(
          Map<String, dynamic>.from(data),
        );
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  String _cacheKey({
    required String anexo,
    required int dayOfWeek,
  }) {
    final normalized = anexo.toLowerCase().replaceAll(' ', '_');
    return 'offline_reservation_window_${normalized}_$dayOfWeek';
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw StateError('Respuesta inválida de Supabase para reserva.');
  }

  _TimeParts _parseTime(String? value) {
    final safeValue = value ?? '08:00';
    final parts = safeValue.split(':');

    final hour = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 8;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;

    return _TimeParts(
      hour: hour,
      minute: minute,
    );
  }

  String _formatHour(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}

class _ReservationWindowResponse {
  final bool hasWindow;
  final int openHour;
  final int openMinute;
  final int closeHour;
  final int closeMinute;
  final String? message;

  const _ReservationWindowResponse({
    required this.hasWindow,
    this.openHour = 8,
    this.openMinute = 0,
    this.closeHour = 8,
    this.closeMinute = 20,
    this.message,
  });

  Map<String, dynamic> toMap() {
    return {
      'has_window': hasWindow,
      'open_hour': openHour,
      'open_minute': openMinute,
      'close_hour': closeHour,
      'close_minute': closeMinute,
      'message': message,
    };
  }

  factory _ReservationWindowResponse.fromMap(Map<String, dynamic> map) {
    return _ReservationWindowResponse(
      hasWindow: map['has_window'] == true,
      openHour: _toInt(
        map['open_hour'],
        fallback: 8,
      ),
      openMinute: _toInt(
        map['open_minute'],
        fallback: 0,
      ),
      closeHour: _toInt(
        map['close_hour'],
        fallback: 8,
      ),
      closeMinute: _toInt(
        map['close_minute'],
        fallback: 20,
      ),
      message: map['message']?.toString(),
    );
  }

  static int _toInt(
      dynamic value, {
        required int fallback,
      }) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

class _CachedReservationWindow {
  final _ReservationWindowResponse window;
  final DateTime fetchedAt;

  const _CachedReservationWindow({
    required this.window,
    required this.fetchedAt,
  });

  bool get isExpired {
    return DateTime.now().difference(fetchedAt) >
        const Duration(minutes: 10);
  }
}

class _TimeParts {
  final int hour;
  final int minute;

  const _TimeParts({
    required this.hour,
    required this.minute,
  });
}