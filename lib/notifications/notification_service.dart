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

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin flutterPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> onDidReceivedNotification(
      NotificationResponse response) async {
    if (response.payload == null) {
      print("No payload to handle for action.");
      return;
    }
    final decodedPayload = jsonDecode(response.payload ?? '{}');

    if (response.actionId == 'snooze_action') {
      // Snooze action tapped
      print("⏰ Snooze tapped! Rescheduling...");
      _handleSnooze(decodedPayload);
    } else if (response.actionId == 'taken_action') {
      _handleTaken(decodedPayload);
    }
  }

  static Future<void> _handleTaken(Map<String, dynamic> payload) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final List<int> ids = (payload['scheduleIds'] as List).cast<int>();

    try {
      for (int id in ids) {
        // Send a POST request to mark the medication as taken
        final httpRes = await http.post(
          Uri.parse('http://54.254.89.173:80/api/medication_history/'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token'
          },
          body: jsonEncode(
              {'schedule_id': id, 'status': "Taken", "note": "None"}),
        );
        if (httpRes.statusCode == 201) {
          // http response: {"success": True, "history_id": history_id}
          print("Medication marked as taken: ${httpRes.statusCode}");
        } else {
          print("Failed to mark medication as taken: ${httpRes.statusCode}");
        }
      }
    } catch (e) {
      print("Error handling taken action: $e");
    }
  }

  static Future<void> _handleSnooze(Map<String, dynamic> payload) async {
    final List<int> ids = (payload['scheduleIds'] as List).cast<int>();
    final title = payload['title'] ?? 'No Title';
    final body = payload['body'] ?? 'No Body';
    final snoozeCount = payload['snoozeCount'] ?? 0;
    if (snoozeCount > 3 || snoozeCount <= 0) {
      // 3 times max otherwise counted as missed
      print("Max snooze count reached. Not rescheduling. $snoozeCount");
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      try {
        for (int id in ids) {
          // Send a POST request to mark the medication as taken
          final httpRes = await http.post(
            Uri.parse('http://54.254.89.173:80/api/medication_history/'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode(
                {'schedule_id': id, 'status': "Missed", "note": "None"}),
          );

          if (httpRes.statusCode == 201) {
            // http response: {"success": True, "history_id": history_id}
            print("Medication marked as taken: ${httpRes.statusCode}");
          } else {
            print("Failed to mark medication as taken: ${httpRes.statusCode}");
          }
        }
      } catch (e) {
        print("Error marking medication as taken: $e");
      }
      return;
    } else {
      final snoozeTime = DateTime.now().add(const Duration(minutes: 10));
      await showScheduledNotification(
        id: title.hashCode,
        scheduleIds: ids,
        title: title,
        body: body,
        dateTime: snoozeTime,
        snoozeCount: snoozeCount + 1,
      );
      print('🔁 Snoozed ($snoozeCount/3)');
    }
  }

  static Future<void> init() async {
    await flutterPlugin.cancelAll(); // For development only, clear all notifications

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
    required List<int> scheduleIds,
    required String title,
    required String body,
    required DateTime dateTime,
    required int snoozeCount,
    bool isRecurring = false
  }) async {
    final payload = jsonEncode({
      'scheduleIds': scheduleIds,
      'title': title,
      'body': body,
      'snoozeCount': snoozeCount,
    });
    print(
        "NotificationService: Scheduling notification: $scheduleIds, $title, $body, $dateTime");
    const NotificationDetails platformDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        "medication_channel",
        "Medication Reminders",
        channelDescription: "Scheduled medication reminders",
        importance: Importance.high,
        priority: Priority.high,
        timeoutAfter: 30000,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction('taken_action', 'Taken',
              showsUserInterface: true, cancelNotification: true),
          AndroidNotificationAction(
            'snooze_action', // unique action id
            'Snooze',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(),
    );

    await flutterPlugin.zonedSchedule(id, title, body,
        tz.TZDateTime.from(dateTime, tz.local), platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: isRecurring ? DateTimeComponents.dayOfWeekAndTime : DateTimeComponents.dateAndTime,
        payload: payload);
  }

  static Future<void> cancelScheduledNotification(int id) async {
    await flutterPlugin.cancel(id);
    print('🗑️ Notification $id cancelled');
  }
}
