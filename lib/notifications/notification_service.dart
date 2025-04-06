/// This file contains the [NotificationService] class, which is responsible for
/// initializing, displaying, and scheduling local notifications using the
/// `flutter_local_notifications` package. It supports both Android and iOS platforms.
///
/// The service includes:
/// - `init`: Initializes the notification plugin and requests necessary permissions.
/// - `onDidReceivedNotification`: Handles the user's interaction with the notification (e.g., taps).
/// - `showScheduledNotification`: Schedules a notification to be shown at a specified time.
///
/// Example usage:
/// ```dart
/// NotificationService.init();
/// NotificationService.showScheduledNotification(
///   id: 1,
///   title: 'Reminder',
///   body: 'Time to take your medication!',
///   dateTime: DateTime.now().add(Duration(hours: 1)),
/// );
/// ```
///
/// This service also demonstrates how to handle actions in notifications (e.g., "Action 1", "Action 2").
/// Notifications are scheduled with support for background handling on both platforms.
library;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin flutterPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> onDidReceivedNotification(
      NotificationResponse response) async {
    // You can navigate or log here
    print("Notification tapped: $response");
    if (response.actionId == 'snooze_action') {
      print("⏰ Snooze tapped! Rescheduling...");
      _handleSnooze(response.id ?? 0);
    }
  }

  static Future<void> _handleSnooze(int notificationId) async {
    final snoozeTime = DateTime.now().add(const Duration(seconds: 5));
    await showScheduledNotification(
      id: notificationId,
      title: '💊 Snoozed Medication Reminder',
      body: 'Reminder: Take your medication',
      dateTime: snoozeTime,
    );
  }

  static Future<void> init() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await flutterPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onDidReceivedNotification,
      onDidReceiveBackgroundNotificationResponse: onDidReceivedNotification,
    );

    await flutterPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showScheduledNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    print(
        "NotificationService: Scheduling notification: $id, $title, $body, $dateTime");
    const NotificationDetails platformDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        "medication_channel",
        "Medication Reminders",
        channelDescription: "Scheduled medication reminders",
        importance: Importance.high,
        priority: Priority.high,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'snooze_action', // unique action id
            'Snooze',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction('id_2', 'Action 2'),
        ],
      ),
      iOS: DarwinNotificationDetails(),
    );

    await flutterPlugin.zonedSchedule(id, title, body,
        tz.TZDateTime.from(dateTime, tz.local), platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time);
  }
}
