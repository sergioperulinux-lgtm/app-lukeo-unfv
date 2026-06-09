// lib/data/datasources/remote/user_remote_datasource.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../supabase/supabase_client_provider.dart';

class RemoteStudentAuthResult {
  final String studentId;
  final String studentCode;
  final String anexoName;
  final String anexoSlug;
  final String alias;
  final int avatarId;
  final String? avatarUrl; // FIX: agregado para recibir URL desde Supabase
  final String? sessionToken;

  const RemoteStudentAuthResult({
    required this.studentId,
    required this.studentCode,
    required this.anexoName,
    required this.anexoSlug,
    required this.alias,
    required this.avatarId,
    this.avatarUrl,
    this.sessionToken,
  });
}

class UserRemoteDatasource {
  final SupabaseClient client;

  UserRemoteDatasource({
    SupabaseClient? client,
  }) : client = client ?? SupabaseClientProvider.client;

  // ─────────────────────────────────────────────────────────────
  // AVATAR — comprimir + subir a Supabase Storage
  // ─────────────────────────────────────────────────────────────

  Future<String> uploadAvatar({
    required File imageFile,
    required String userId,
  }) async {
    try {
      final compressedFile = await _compressImage(imageFile, userId);
      final fileToUpload = compressedFile ?? imageFile;

      const bucket = 'avatars';
      final filePath = '$userId.jpg';

      await client.storage.from(bucket).upload(
        filePath,
        fileToUpload,
        fileOptions: const FileOptions(
          contentType: 'image/jpeg',
          upsert: true,
        ),
      );

      final publicUrl = client.storage.from(bucket).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      debugPrint('❌ uploadAvatar error: $e');
      throw AppException(
        'No se pudo subir la foto de perfil.',
        code: 'UPLOAD_AVATAR_ERROR',
        cause: e,
      );
    }
  }

  Future<File?> _compressImage(File file, String userId) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = p.join(dir.path, 'avatar_$userId.jpg');

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        minWidth: 150,
        minHeight: 150,
        quality: 75,
        format: CompressFormat.jpeg,
      );

      return result != null ? File(result.path) : null;
    } catch (e) {
      debugPrint('⚠️ compressImage falló, usando original: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // AUTH — registro y login
  // ─────────────────────────────────────────────────────────────

  Future<RemoteStudentAuthResult> registerStudent({
    required String studentCode,
    required String dni,
    required String anexo,
    required String alias,
    required int avatarId,
    required String deviceId,
    String? avatarUrl,
  }) async {
    try {
      final response = await client.rpc(
        'app_register_student',
        params: {
          'p_student_code': studentCode.trim(),
          'p_dni': dni.trim(),
          'p_anexo': anexo.trim(),
          'p_alias': alias.trim(),
          'p_avatar_id': avatarId,
          'p_device_id': deviceId.trim(),
          // Envía la URL solo si existe — parámetro DEFAULT NULL en la función SQL
          if (avatarUrl != null && avatarUrl.isNotEmpty)
            'p_avatar_url': avatarUrl,
        },
      );

      final map = _asMap(response);
      _throwIfNotOk(map);

      return _mapAuthResult(map, requireSessionToken: true);
    } on PostgrestException catch (e) {
      final message = _formatPostgrestError(e);
      debugPrint('❌ registerStudent PostgrestException');
      debugPrint(message);
      throw AppException(message, code: e.code, cause: e);
    } on AppException {
      rethrow;
    } catch (e) {
      debugPrint('❌ registerStudent error inesperado: $e');
      throw AppException(
        'Error inesperado al registrar estudiante: $e',
        cause: e,
      );
    }
  }

  Future<RemoteStudentAuthResult> loginStudent({
    required String studentCode,
    required String deviceId,
    required String sessionToken,
  }) async {
    try {
      final response = await client.rpc(
        'app_login_student',
        params: {
          'p_student_code': studentCode.trim(),
          'p_device_id': deviceId.trim(),
          'p_session_token': sessionToken.trim(),
        },
      );

      final map = _asMap(response);
      _throwIfNotOk(map);

      return _mapAuthResult(map);
    } on PostgrestException catch (e) {
      final message = _formatPostgrestError(e);
      debugPrint('❌ loginStudent PostgrestException');
      debugPrint(message);
      throw AppException(message, code: e.code, cause: e);
    } on AppException {
      rethrow;
    } catch (e) {
      debugPrint('❌ loginStudent error inesperado: $e');
      throw AppException(
        'Error inesperado al iniciar sesión: $e',
        cause: e,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Helpers privados
  // ─────────────────────────────────────────────────────────────

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const AppException(
      'Respuesta inválida de Supabase.',
      code: 'INVALID_SUPABASE_RESPONSE',
    );
  }

  void _throwIfNotOk(Map<String, dynamic> map) {
    if (map['ok'] == true) return;

    final errorCode = map['error_code']?.toString();

    if (map['requires_registration'] == true) {
      throw AppException(
        map['message']?.toString() ?? 'El código no está registrado.',
        code: 'REQUIRES_REGISTRATION',
      );
    }

    if (map['requires_dni'] == true) {
      throw AppException(
        map['message']?.toString() ?? 'Se requiere validar nuevamente con DNI.',
        code: 'REQUIRES_DNI',
      );
    }

    throw AppException(
      map['message']?.toString() ?? 'Operación no permitida.',
      code: errorCode ?? 'REMOTE_AUTH_ERROR',
    );
  }

  RemoteStudentAuthResult _mapAuthResult(
      Map<String, dynamic> map, {
        bool requireSessionToken = false,
      }) {
    final sessionToken = map['session_token']?.toString();

    if (requireSessionToken && (sessionToken == null || sessionToken.isEmpty)) {
      throw const AppException(
        'Supabase no devolvió token de sesión.',
        code: 'MISSING_SESSION_TOKEN',
      );
    }

    return RemoteStudentAuthResult(
      studentId: map['student_id'].toString(),
      studentCode: map['student_code'].toString(),
      anexoName: map['anexo_name'].toString(),
      anexoSlug: map['anexo_slug'].toString(),
      alias: map['alias'].toString(),
      avatarId: int.tryParse(map['avatar_id'].toString()) ?? 0,
      // FIX: ahora se lee avatar_url de la respuesta de Supabase
      avatarUrl: map['avatar_url']?.toString(),
      sessionToken: sessionToken,
    );
  }

  String _formatPostgrestError(PostgrestException e) {
    final parts = <String>[
      'No se pudo registrar el estudiante.',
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