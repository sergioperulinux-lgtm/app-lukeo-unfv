import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_channels.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  static Future<bool?> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return android?.requestNotificationsPermission();
  }

  static Future<void> showMenuNotification(String body) async {
    await _show(1001, '🍽️ Menú de hoy', body, NotificationChannels.menuId, NotificationChannels.menuName);
  }

  static Future<void> showReservationNotification(String body) async {
    await _show(2001, '🔥 Reserva Lukeo', body, NotificationChannels.reservationId, NotificationChannels.reservationName);
  }

  static Future<void> _show(int id, String title, String body, String channelId, String channelName) async {
    final android = AndroidNotificationDetails(channelId, channelName, importance: Importance.max, priority: Priority.high);
    await _plugin.show(id, title, body, NotificationDetails(android: android));
  }
}
