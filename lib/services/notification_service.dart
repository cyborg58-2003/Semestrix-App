// services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications
  static Future<void> init() async {
    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings =
          InitializationSettings(android: androidSettings, iOS: iosSettings);

      await _notifications.initialize(settings);

      // Request FCM permission
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      // Silently fail - notifications are not critical for app functionality
      debugPrint('Error initializing notifications: $e');
    }
  }

  /// Schedule a notification 2 hours before the given deadline
  static Future<void> scheduleDeadlineNotification({
    required String id,
    required String title,
    required String body,
    required DateTime deadline,
  }) async {
    try {
      final now = DateTime.now();
      if (deadline.isBefore(now)) return;

      final scheduledDate = deadline.subtract(const Duration(hours: 2));
      if (scheduledDate.isBefore(now)) return;

      await _notifications.zonedSchedule(
        id.hashCode,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'deadlines',
            'Deadlines',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // New v19+ parameters
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: null, // optional
      );
    } catch (e) {
      // Silently fail - notifications are not critical for app functionality
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Cancel a scheduled notification by id
  static Future<void> cancelNotification(String id) async {
    await _notifications.cancel(id.hashCode);
  }

  /// Cancel all notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
