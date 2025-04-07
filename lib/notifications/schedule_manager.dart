import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_store.dart';
import 'notification_service.dart';

class ScheduleManager {
  static Future<void> scheduleMedication({
    required String scheduleId,
    required DateTime time,
    required String medName,
    required String mapKey, //e.g. "Monday 08:00"
    String? endDate,
  }) async {
    // scheduleMedication for a specific time and medication name
    // Storing schedule id of the notification in shared preferences
    // Storing the time to medication in shared preferences

    final timeToMeds = await NotificationStore.getTimeToMeds();

    final Map<String, String> scheduleInfo = {
      'scheduleId': scheduleId,
      'medName': medName,
    };

    if (timeToMeds.containsKey(mapKey)) {
      // already scheduled? skip
      print(timeToMeds[mapKey]?.any((e) => e['scheduleId'] == scheduleId));
      if (timeToMeds[mapKey]?.any((e) => e['scheduleId'] == scheduleId) ??
          false) {
        print("Already scheduled for $mapKey with scheduleId: $scheduleId");
        return;
      }

      timeToMeds[mapKey]!.add(scheduleInfo);
      await NotificationService.cancelScheduledNotification(mapKey.hashCode);
    } else {
      timeToMeds[mapKey] = [scheduleInfo];
    }

    await NotificationStore.saveTimeToMeds(timeToMeds);

    await NotificationService.showScheduledNotification(
        id: mapKey.hashCode,
        scheduleIds: timeToMeds[mapKey]!
            .map((e) => int.parse(e['scheduleId']!))
            .toList(),
        title: 'Medication Reminder',
        body:
            'Take: ${timeToMeds[mapKey]!.map((e) => e['medName']).join(', ')}',
        dateTime: time,
        snoozeCount: 1,
        isRecurring: true);

    // Save metadata for background cleanup
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'schedule_meta_$scheduleId',
        jsonEncode({
          'end_date': endDate, // or actual date if available
          'map_key': mapKey, // for easy lookup
          'med_name': medName,
          'time': time.toIso8601String(),
        }));

    print(
        "Scheduled notification for $scheduleId at ${DateFormat.Hm().format(time)}");
  }

  static Future<void> deleteSchedulesByMedicationName(String medName) async {
    final prefs = await SharedPreferences.getInstance();
    final timeMap = await NotificationStore.getTimeToMeds();
    List<List<String>> toBeDeleted = [];
    for (final entry in timeMap.entries) {
      final mapKey = entry.key;
      final scheduleInfos = entry.value;

      for (final medEntry in scheduleInfos) {
        final id = medEntry['scheduleId'];
        final name = medEntry['medName'];

        if (name == medName && id != null) {
          final metaRaw = prefs.getString('schedule_meta_$id');
          String timeStr = jsonDecode(metaRaw!)['time'];
          toBeDeleted.add([id, mapKey, timeStr]);
          await prefs.remove('schedule_meta_$id');
        }
      }
    }
    for (final entry in toBeDeleted) {
      await NotificationStore.removeSchedule(entry[0], entry[1], medName, entry[2]);
    }

    print('🧼 Deleted all schedules for medication: $medName');
    NotificationStore.printSchedules();
  }

  static int getWeekdayNumber(String weekday) {
    switch (weekday.toLowerCase()) {
      case 'monday':
        return DateTime.monday;
      case 'tuesday':
        return DateTime.tuesday;
      case 'wednesday':
        return DateTime.wednesday;
      case 'thursday':
        return DateTime.thursday;
      case 'friday':
        return DateTime.friday;
      case 'saturday':
        return DateTime.saturday;
      case 'sunday':
        return DateTime.sunday;
      default:
        throw Exception('Invalid weekday: $weekday');
    }
  }
}
