import '../repositories/notification_repository.dart';

class ScheduleDailyAlertsUsecase {
  final NotificationRepository repository;
  ScheduleDailyAlertsUsecase(this.repository);
  Future<void> call() => repository.sendTestNotification();
}
