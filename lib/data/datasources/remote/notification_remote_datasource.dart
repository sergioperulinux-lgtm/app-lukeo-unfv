import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/notifications/local_notification_service.dart';
import '../../../domain/models/notification_preference.dart';
import '../../supabase/supabase_client_provider.dart';

class NotificationRemoteDatasource {
  final SupabaseClient client;

  NotificationRemoteDatasource({
    SupabaseClient? client,
  }) : client = client ?? SupabaseClientProvider.client;

  Future<NotificationPreference> getPreferences({
    required String studentCode,
  }) async {
    try {
      final response = await client.rpc(
        'app_get_notification_preferences',
        params: {
          'p_student_code': studentCode.trim(),
        },
      );

      final map = _asMap(response);

      if (map['ok'] != true) {
        throw AppException(
          map['message']?.toString() ??
              'No se pudo cargar las preferencias de notificación.',
          code: map['error_code']?.toString() ?? 'NOTIFICATION_REMOTE_ERROR',
        );
      }

      return NotificationPreference.fromMap(map);
    } on PostgrestException catch (e) {
      throw AppException(
        _formatPostgrestError(e),
        code: e.code,
        cause: e,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      debugPrint('❌ getNotificationPreferences error: $e');

      throw AppException(
        'Error inesperado al cargar alertas: $e',
        cause: e,
      );
    }
  }

  Future<NotificationPreference> savePreferences({
    required String studentCode,
    required NotificationPreference preference,
  }) async {
    try {
      final response = await client.rpc(
        'app_save_notification_preferences',
        params: preference.toRpcParams(
          studentCode: studentCode.trim(),
        ),
      );

      final map = _asMap(response);

      if (map['ok'] != true) {
        throw AppException(
          map['message']?.toString() ??
              'No se pudo guardar las preferencias de notificación.',
          code: map['error_code']?.toString() ?? 'NOTIFICATION_SAVE_ERROR',
        );
      }

      return NotificationPreference.fromMap(map);
    } on PostgrestException catch (e) {
      throw AppException(
        _formatPostgrestError(e),
        code: e.code,
        cause: e,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      debugPrint('❌ saveNotificationPreferences error: $e');

      throw AppException(
        'Error inesperado al guardar alertas: $e',
        cause: e,
      );
    }
  }

  Future<bool> requestPermission() async {
    try {
      return await LocalNotificationService.requestPermission() ?? false;
    } catch (e) {
      debugPrint('❌ requestNotificationPermission error: $e');
      return false;
    }
  }

  Future<void> sendTestNotification() async {
    try {
      await LocalNotificationService.showReservationNotification(
        'Tus alertas Lukeo están activas.',
      );
    } catch (e) {
      debugPrint('❌ sendTestNotification error: $e');

      throw AppException(
        'No se pudo enviar la notificación de prueba.',
        cause: e,
      );
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const AppException(
      'Respuesta inválida de Supabase al cargar alertas.',
      code: 'INVALID_NOTIFICATION_RESPONSE',
    );
  }

  String _formatPostgrestError(PostgrestException e) {
    final parts = <String>[
      'No se pudo sincronizar las alertas con Supabase.',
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