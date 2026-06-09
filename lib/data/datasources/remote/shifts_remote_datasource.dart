import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../domain/models/shift_status.dart';
import '../../supabase/supabase_client_provider.dart';

class ShiftsRemoteDatasource {
  final SupabaseClient client;

  ShiftsRemoteDatasource({
    SupabaseClient? client,
  }) : client = client ?? SupabaseClientProvider.client;

  Future<List<ShiftStatus>> getShifts(String anexo) async {
    final safeAnexo = anexo.trim();
    final cacheKey = _cacheKey(safeAnexo);

    try {
      final response = await client.rpc(
        'app_get_shift_status_by_anexo',
        params: {
          'p_anexo': safeAnexo,
        },
      );

      final map = _asMap(response);

      if (map['ok'] != true) {
        throw AppException(
          map['message']?.toString() ?? 'No se pudo cargar los turnos.',
          code: map['error_code']?.toString() ?? 'SHIFTS_REMOTE_ERROR',
        );
      }

      await _saveCache(
        key: cacheKey,
        map: map,
      );

      return _mapShifts(map);
    } on AppException {
      final cached = await _readCache(cacheKey);

      if (cached != null) {
        return _mapShifts(cached);
      }

      rethrow;
    } on PostgrestException catch (e) {
      final cached = await _readCache(cacheKey);

      if (cached != null) {
        debugPrint('⚠️ Usando turnos en caché por error Supabase.');
        return _mapShifts(cached);
      }

      final message = _formatPostgrestError(e);

      debugPrint('❌ getShifts PostgrestException');
      debugPrint(message);

      throw AppException(
        message,
        code: e.code,
        cause: e,
      );
    } catch (e) {
      final cached = await _readCache(cacheKey);

      if (cached != null) {
        debugPrint('⚠️ Usando turnos en caché por falta de conexión.');
        return _mapShifts(cached);
      }

      debugPrint('❌ getShifts error inesperado: $e');

      throw AppException(
        'No se pudo cargar los turnos y no hay datos guardados sin conexión.',
        cause: e,
      );
    }
  }

  List<ShiftStatus> _mapShifts(Map<String, dynamic> map) {
    final rawShifts = map['shifts'];

    if (rawShifts is! List) {
      return const [];
    }

    return rawShifts.map((item) {
      final shiftMap = _asMap(item);

      return ShiftStatus(
        name: shiftMap['shift_name']?.toString() ?? 'Turno',
        timeRange: shiftMap['time_range']?.toString() ?? '',
        availableSlots: _toInt(shiftMap['available_slots']),
        occupiedSlots: _toInt(shiftMap['occupied_slots']),
        demand: _mapDemand(shiftMap['status']?.toString()),
      );
    }).toList();
  }

  Future<void> _saveCache({
    required String key,
    required Map<String, dynamic> map,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    final payload = {
      'cached_at': DateTime.now().toIso8601String(),
      'data': map,
    };

    await preferences.setString(
      key,
      jsonEncode(payload),
    );
  }

  Future<Map<String, dynamic>?> _readCache(String key) async {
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
        return data;
      }

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  String _cacheKey(String anexo) {
    final normalized = anexo.toLowerCase().replaceAll(' ', '_');
    return 'offline_shift_status_$normalized';
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const AppException(
      'Respuesta inválida de Supabase al cargar turnos.',
      code: 'INVALID_SHIFTS_RESPONSE',
    );
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  ShiftDemand _mapDemand(String? status) {
    switch (status) {
      case 'recommended':
        return ShiftDemand.recommended;
      case 'high_demand':
        return ShiftDemand.highDemand;
      case 'full':
      case 'closed':
        return ShiftDemand.full;
      case 'available':
      default:
        return ShiftDemand.available;
    }
  }

  String _formatPostgrestError(PostgrestException e) {
    final parts = <String>[
      'No se pudo cargar los turnos desde Supabase.',
      'Mensaje: ${e.message}',
    ];

    if (e.details != null && e.details.toString().isNotEmpty) {
      parts.add('Detalle: ${e.details}');
    }

    if (e.hint != null && e.hint.toString().isNotEmpty) {
      parts.add('Sugerencia: ${e.hint}');
    }

    if (e.code != null && e.code.toString().isNotEmpty) {
      parts.add('Código: ${e.code}');
    }

    return parts.join('\n');
  }
}