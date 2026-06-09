// lib/data/datasources/local/user_local_datasource.dart

import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../domain/models/app_user.dart';
import '../../../domain/models/app_user_status.dart';

class UserLocalDatasource {
  final SharedPreferences preferences;
  final SecureStorageService secureStorage;

  UserLocalDatasource({
    required this.preferences,
    required this.secureStorage,
  });

  static const _studentCode    = 'studentCode';
  static const _dni            = 'dni';
  static const _anexo          = 'anexo';
  static const _alias          = 'alias';
  static const _avatarId       = 'avatarId';
  static const _avatarUrl      = 'avatarUrl';
  static const _hasData        = 'hasCompletedStudentData';
  static const _hasProfile     = 'hasCompletedProfile';
  static const _notifications  = 'notificationsEnabled';
  static const _deviceId       = 'deviceId';
  static const _sessionToken   = 'sessionToken';
  // Nuevos campos UNFV
  static const _fullName       = 'fullName';
  static const _faculty        = 'faculty';
  static const _school         = 'school';
  static const _predio         = 'predio';

  Future<AppUserStatus> checkStatus() async {
    final hasData    = preferences.getBool(_hasData)    ?? false;
    final hasProfile = preferences.getBool(_hasProfile) ?? false;
    if (!hasData)    return AppUserStatus.firstTime;
    if (!hasProfile) return AppUserStatus.needsProfile;
    return AppUserStatus.ready;
  }

  Future<AppUser?> getUser() async {
    final status = await checkStatus();
    if (status != AppUserStatus.ready &&
        status != AppUserStatus.needsProfile) return null;

    final code = await secureStorage.read(_studentCode) ?? '';
    final dni  = await secureStorage.read(_dni)         ?? '';

    return AppUser(
      studentCode:           code,
      dni:                   dni,
      anexo:                 preferences.getString(_anexo)   ?? 'Ingeniería',
      alias:                 preferences.getString(_alias)   ?? 'Estudiante_UNFV',
      avatarId:              preferences.getInt(_avatarId)   ?? 0,
      avatarUrl:             preferences.getString(_avatarUrl),
      notificationsEnabled:  preferences.getBool(_notifications) ?? true,
      hasCompletedOnboarding: preferences.getBool(_hasProfile) ?? false,
      // Campos UNFV — se sincronizan cuando el estudiante hace login en UNFV
      fullName: preferences.getString(_fullName),
      faculty:  preferences.getString(_faculty),
      school:   preferences.getString(_school),
      predio:   preferences.getString(_predio),
    );
  }

  Future<void> saveStudentData({
    required String studentCode,
    required String dni,
    required String anexo,
  }) async {
    await secureStorage.write(_studentCode, studentCode);
    await secureStorage.write(_dni, dni);
    await preferences.setString(_anexo, anexo);
    await preferences.setBool(_hasData, true);
  }

  Future<void> saveProfile({
    required String alias,
    required int avatarId,
  }) async {
    await preferences.setString(_alias, alias);
    await preferences.setInt(_avatarId, avatarId);
    await preferences.setBool(_hasProfile, true);
  }

  /// Guarda URL pública de Supabase Storage
  Future<void> saveAvatarUrl(String url) async {
    await preferences.setString(_avatarUrl, url);
  }

  String? getAvatarUrl() => preferences.getString(_avatarUrl);

  /// Sincroniza los datos UNFV (predio, facultad, nombre) cuando se obtienen
  Future<void> saveUnfvData({
    required String fullName,
    required String faculty,
    required String school,
    required String predio,
  }) async {
    await preferences.setString(_fullName, fullName);
    await preferences.setString(_faculty,  faculty);
    await preferences.setString(_school,   school);
    await preferences.setString(_predio,   predio);
  }

  Future<void> updateUser(AppUser user) async {
    await secureStorage.write(_studentCode, user.studentCode);
    await secureStorage.write(_dni, user.dni);

    await preferences.setString(_anexo, user.anexo);
    await preferences.setString(_alias, user.alias);
    await preferences.setInt(_avatarId, user.avatarId);
    await preferences.setBool(_notifications, user.notificationsEnabled);
    await preferences.setBool(_hasData, true);
    await preferences.setBool(_hasProfile, user.hasCompletedOnboarding);

    if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      await preferences.setString(_avatarUrl, user.avatarUrl!);
    }

    // Persistir campos UNFV si vienen en el modelo
    if (user.fullName != null) await preferences.setString(_fullName, user.fullName!);
    if (user.faculty  != null) await preferences.setString(_faculty,  user.faculty!);
    if (user.school   != null) await preferences.setString(_school,   user.school!);
    if (user.predio   != null) await preferences.setString(_predio,   user.predio!);
  }

  Future<String> getOrCreateDeviceId() async {
    final current = await secureStorage.read(_deviceId);
    if (current != null && current.isNotEmpty) return current;
    final created = _generateSecureToken();
    await secureStorage.write(_deviceId, created);
    return created;
  }

  Future<String?> getSessionToken()              => secureStorage.read(_sessionToken);
  Future<void>    saveSessionToken(String token) => secureStorage.write(_sessionToken, token);
  Future<String>  getStoredDni() async           => await secureStorage.read(_dni) ?? '';

  Future<void> clear() async {
    final deviceId     = await secureStorage.read(_deviceId);
    final sessionToken = await secureStorage.read(_sessionToken);
    final dni          = await secureStorage.read(_dni);

    await secureStorage.clear();
    await preferences.clear();

    if (deviceId     != null && deviceId.isNotEmpty)     await secureStorage.write(_deviceId, deviceId);
    if (sessionToken != null && sessionToken.isNotEmpty) await secureStorage.write(_sessionToken, sessionToken);
    if (dni          != null && dni.isNotEmpty)          await secureStorage.write(_dni, dni);
  }

  String _generateSecureToken() {
    final random = Random.secure();
    final bytes  = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}