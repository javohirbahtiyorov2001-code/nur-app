import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  static Future<void> schedulePrayerNotification({
    required int id,
    required String prayerName,
    required DateTime time,
  }) async {
    if (time.isBefore(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id,
      'Prayer Time 🕌',
      "It's time for $prayerName prayer",
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'prayer_channel', 'Prayer Times',
          channelDescription: 'Prayer time notifications',
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('adhan'),
        ),
        iOS: DarwinNotificationDetails(
          sound: 'adhan.aiff',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelAll() async => await _plugin.cancelAll();

  static Future<void> showInstant({
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      0, title, body,
      const NotificationDetails(
        android: AndroidNotificationDetails('general', 'General'),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
