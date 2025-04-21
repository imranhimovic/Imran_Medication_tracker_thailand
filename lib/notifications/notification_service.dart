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
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:medicine_tracker/main.dart';
import 'package:medicine_tracker/notifications/notification_helpers.dart';
import 'package:medicine_tracker/notifications/notification_popup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin flutterPlugin =
      FlutterLocalNotificationsPlugin();

  @pragma('vm:entry-point')
  static void notificationTapBackground(
      NotificationResponse notificationResponse) {
    // ✅ Required for background execution
    WidgetsFlutterBinding.ensureInitialized();
    tz.initializeTimeZones();

    NotificationService.onDidReceivedNotification(notificationResponse);
  }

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

    // Navigate to pop up
    // Note text box for overall note/ health status
    // Blood pressure has additional text boxes for systolic, diastolic, and pulse, status = Performed
    // Blood pressure has a text box for sugar_level status = Performed
    // make payload
    final popupPayload = await buildPayloadFromScheduleIds(ids);
    print("Popup payload: $popupPayload");
    int i = 0;
    while (navigatorKey.currentState == null && i < 10) {
      await Future.delayed(Duration(milliseconds: 50));
      print("Waiting for navigatorKey.currentState to be initialized... $i");
      i++;
    }
    final result = await navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (_) => MedicationReminderPopup(payload: popupPayload),
      ),
    );

    try {
      for (int id in ids) {
        String? remindingType =
            jsonDecode(prefs.getString('schedule_meta_$id')!)["med_name"];
        String url;
        Map<String, dynamic> bodyPayload;
        switch (remindingType) {
          // temporary
          case 'Blood Pressure':
            bodyPayload = formatPayload(id, note:result['note'],
                systolic: result['systolic'],
                diastolic: result['diastolic'],
                pulse: result['pulse']);
            url = 'http://54.254.89.173:80/api/activity_history/blood_pressure';
            break;
          case 'Blood Sugar Level':
            bodyPayload =
                formatPayload(id, note:result['note'], sugarLevel: result['sugar']);
            url = 'http://54.254.89.173:80/api/activity_history/blood_sugar';
            break;
          default:
            bodyPayload = formatPayload(id, note:result['note']);
            url = 'http://54.254.89.173:80/api/medication_history/';
            break;
        }
        print("Payload: $bodyPayload, ScheduleID: $id, Type: $remindingType");

        // Send a POST request to mark the medication as taken
        final httpRes = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token'
          },
          body: jsonEncode(bodyPayload),
        );
        if (httpRes.statusCode == 201 || httpRes.statusCode == 200) {
          // http response: {"success": True, "history_id": history_id}
          print("Medication marked as taken: ${httpRes.statusCode}");
        } else {
          print(url);
          print(
              "Failed to mark medication as taken: ${httpRes.statusCode}: ${httpRes.body}}");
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
    if (snoozeCount > 2 || snoozeCount <= 0) {
      // 3 times max otherwise counted as missed
      print("Max snooze count reached. Not rescheduling. $snoozeCount");
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      try {
        for (int id in ids) {
          String? remindingType =
              jsonDecode(prefs.getString('schedule_meta_$id')!)["med_name"];
          String url;
          Map<String, dynamic> bodyPayload;
          switch (remindingType) {
            // temporary
            case 'Blood Pressure':
              url =
                  'http://54.254.89.173:80/api/activity_history/blood_pressure';
              break;
            case 'Blood Sugar Level':
              url = 'http://54.254.89.173:80/api/activity_history/blood_sugar';
              break;
            default:
              url = 'http://54.254.89.173:80/api/medication_history/';
              break;
          }
          bodyPayload = formatPayload(id, status: 'Missed');
          // Send a POST request to mark the medication as taken
          final httpRes = await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode(bodyPayload),
          );

          if (httpRes.statusCode == 201) {
            // http response: {"success": True, "history_id": history_id}
            print("Medication marked as taken: ${httpRes.statusCode}");
          } else {
            print(httpRes.body);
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
    await flutterPlugin
        .cancelAll(); // For development only, clear all notifications

    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('food');
    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await flutterPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onDidReceivedNotification,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await flutterPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showScheduledNotification(
      {required int id,
      required List<int> scheduleIds,
      required String title,
      required String body,
      required DateTime dateTime,
      required int snoozeCount,
      bool isRecurring = false}) async {
    final payload = jsonEncode({
      'scheduleIds': scheduleIds,
      'title': title,
      'body': body,
      'snoozeCount': snoozeCount,
    });

    // final String iconName = getIconFromBody(body);

    final List<String> lines = body
        .split('\n'); // depends it could have one line or two line split by \n

    final InboxStyleInformation btinfo =
        InboxStyleInformation(lines, contentTitle: title, summaryText: body);

    final NotificationDetails platformDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        "Medication Channel",
        "Medication Reminders",
        icon: "food",
        channelDescription: "Scheduled medication reminders",
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('flute_noti'),
        largeIcon: DrawableResourceAndroidBitmap("sample_large_icon"),
        styleInformation: btinfo,
        timeoutAfter: 30000,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction('taken_action', 'Taken',
              showsUserInterface: true, cancelNotification: true),
          AndroidNotificationAction(
            'snooze_action', // unique action id
            'Snooze',
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(),
    );

    await flutterPlugin.zonedSchedule(id, title, body,
        tz.TZDateTime.from(dateTime, tz.local), platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: isRecurring
            ? DateTimeComponents.dayOfWeekAndTime
            : DateTimeComponents.dateAndTime,
        payload: payload);
  }

  static Future<void> cancelScheduledNotification(int id) async {
    await flutterPlugin.cancel(id);
    print('🗑️ Notification $id cancelled');
  }
}
