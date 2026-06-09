// lib/data/datasources/remote/menu_remote_datasource.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../domain/models/menu_day.dart';
import '../../../domain/models/weekly_menu.dart';
import '../../supabase/supabase_client_provider.dart';

class MenuRemoteDatasource {
  final SupabaseClient client;

  MenuRemoteDatasource({SupabaseClient? client})
      : client = client ?? SupabaseClientProvider.client;

  /// Llama a la función app_get_menu_by_anexo para obtener
  /// el menú completo (desayuno+almuerzo+cena) de la semana actual
  Future<WeeklyMenu> getWeeklyMenu(String anexo) async {
    final safeAnexo = anexo.trim().toLowerCase();
    final cacheKey = 'offline_weekly_menu_$safeAnexo';

    // Carga la semana completa — llamamos de lun a vie
    final now = DateTime.now();
    final lunes = now.subtract(Duration(days: now.weekday - 1));

    try {
      final days = <MenuDay>[];

      for (int i = 0; i < 5; i++) {
        final fecha = lunes.add(Duration(days: i));
        final fechaStr =
            '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';

        final response = await client.rpc(
          'app_get_menu_by_anexo',
          params: {
            'p_anexo_slug': safeAnexo,
            'p_fecha': fechaStr,
          },
        );

        final map = _asMap(response);

        if (map['ok'] == true) {
          days.add(MenuDay.fromJson({
            'fecha':    fechaStr,
            'desayuno': map['desayuno'],
            'almuerzo': map['almuerzo'],
            'cena':     map['cena'],
            'available': true,
          }));
        }
      }

      final menu = WeeklyMenu(
        anexo: safeAnexo,
        weekStart: lunes,
        days: days,
      );

      // Guardar en caché
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cacheKey, jsonEncode({
        'cached_at': now.toIso8601String(),
        'days': days.map((d) => {
          'fecha':    d.date.toIso8601String(),
          'desayuno': _comidaToJson(d.desayuno, 'desayuno'),
          'almuerzo': _comidaToJson(d.almuerzo, 'almuerzo'),
          'cena':     _comidaToJson(d.cena, 'cena'),
          'available': d.available,
        }).toList(),
      }));

      return menu;

    } on PostgrestException catch (e) {
      debugPrint('❌ getWeeklyMenu PostgrestException: ${e.message}');
      final cached = await _readCache(cacheKey, lunes);
      if (cached != null) return cached;
      throw AppException('No se pudo cargar el menú.', code: e.code, cause: e);
    } catch (e) {
      debugPrint('⚠️ getWeeklyMenu error: $e');
      final cached = await _readCache(cacheKey, lunes);
      if (cached != null) return cached;
      throw AppException(
          'No se pudo cargar el menú y no hay datos guardados.', cause: e);
    }
  }

  Map<String, dynamic> _comidaToJson(MenuComida c, String tipo) {
    if (tipo == 'desayuno') {
      return {
        'bebida_caliente': c.bebidaCaliente,
        'pan': c.pan,
        'fruta': c.fruta,
      };
    } else if (tipo == 'almuerzo') {
      return {
        'entrada': c.entrada,
        'segundo': c.segundo,
        'refresco': c.refresco,
        'fruta_postre': c.frutaPostre,
      };
    } else {
      return {
        'segundo': c.cenaSegundo,
        'fruta': c.cenaFruta,
        'refresco': c.cenaRefresco,
      };
    }
  }

  Future<WeeklyMenu?> _readCache(String key, DateTime lunes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      final rawDays = payload['days'] as List<dynamic>?;
      if (rawDays == null) return null;
      final days = rawDays
          .map((d) => MenuDay.fromJson(Map<String, dynamic>.from(d)))
          .toList();
      debugPrint('✅ Usando menú en caché.');
      return WeeklyMenu(
          anexo: key.replaceAll('offline_weekly_menu_', ''),
          weekStart: lunes,
          days: days);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const AppException('Respuesta inválida de Supabase al cargar menú.',
        code: 'INVALID_MENU_RESPONSE');
  }
}