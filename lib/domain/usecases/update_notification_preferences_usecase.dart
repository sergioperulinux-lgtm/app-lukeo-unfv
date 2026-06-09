import '../models/notification_preference.dart';
import '../repositories/notification_repository.dart';

class UpdateNotificationPreferencesUsecase {
  final NotificationRepository repository;

  const UpdateNotificationPreferencesUsecase(this.repository);

  Future<NotificationPreference> call({
    required String studentCode,
    required NotificationPreference preference,
  }) {
    return repository.savePreferences(
      studentCode: studentCode,
      preference: preference,
    );
  }
}