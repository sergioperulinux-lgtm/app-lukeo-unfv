import '../models/notification_preference.dart';

abstract class NotificationRepository {
  Future<NotificationPreference> getPreferences({
    required String studentCode,
  });

  Future<NotificationPreference> savePreferences({
    required String studentCode,
    required NotificationPreference preference,
  });

  Future<bool> requestPermission();

  Future<void> sendTestNotification();
}