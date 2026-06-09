import '../../domain/models/notification_preference.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/remote/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDatasource remote;

  NotificationRepositoryImpl({
    required this.remote,
  });

  @override
  Future<NotificationPreference> getPreferences({
    required String studentCode,
  }) {
    return remote.getPreferences(
      studentCode: studentCode,
    );
  }

  @override
  Future<NotificationPreference> savePreferences({
    required String studentCode,
    required NotificationPreference preference,
  }) {
    return remote.savePreferences(
      studentCode: studentCode,
      preference: preference,
    );
  }

  @override
  Future<bool> requestPermission() {
    return remote.requestPermission();
  }

  @override
  Future<void> sendTestNotification() {
    return remote.sendTestNotification();
  }
}