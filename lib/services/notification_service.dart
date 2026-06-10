import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {

  static final FlutterLocalNotificationsPlugin
  notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> scheduleNotification(
      int waitingSeconds) async {

    await notificationsPlugin.zonedSchedule(
      0,
      '🌻 Цветок хочет пить',
      'Пора выпить воду!',
      tz.TZDateTime.now(tz.local).add(
        Duration(seconds: waitingSeconds),
      ),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'water_channel',
          'Water Reminder',
          channelDescription: 'Напоминания о воде',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancelAll() async {
    await notificationsPlugin.cancelAll();
  }
}