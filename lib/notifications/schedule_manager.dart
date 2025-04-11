import 'dart:convert';

import 'package:medicine_tracker/notifications/notification_helpers.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:synchronized/synchronized.dart';

import 'notification_store.dart';

import 'notification_service.dart';

final Lock _lock = Lock();

class ScheduleManager {
  static Future<void> init() async {
    await NotificationService.init();
    await cleanupExpiredSchedules();
  }

  static Future<void> _scheduleMedication({
    required String scheduleId,
    required DateTime time,
    required String medName,
    required String mapKey, //e.g. "Monday 08:00"

    String? endDate,
    String? dosage,
  }) async {
    // scheduleMedication for a specific time and medication name

    // Storing schedule id of the notification in shared preferences

    // Storing the time to medication in shared preferences

    await _lock.synchronized(() async {
      final timeToMeds = await NotificationStore.getTimeToMeds();

      final Map<String, String> scheduleInfo = {
        'scheduleId': scheduleId,
        'medName': medName,
      };

      if (timeToMeds.containsKey(mapKey)) {
        // already scheduled? skip

        if (timeToMeds[mapKey]?.any((e) => e['scheduleId'] == scheduleId) ??
            false) {
          print("Scheduling $medName for $mapKey at $time, already scheduled");

          // print("Already scheduled for $mapKey with scheduleId: $scheduleId");

          return;
        }

        print(
            "Scheduling $medName for $mapKey at $time, adding to existing schedule");

        timeToMeds[mapKey]!.add(scheduleInfo);

        await NotificationService.cancelScheduledNotification(mapKey.hashCode);
      } else {
        timeToMeds[mapKey] = [scheduleInfo];
      }

      print("timeToMeds: $timeToMeds");

      await NotificationStore.saveTimeToMeds(timeToMeds);

      await NotificationService.showScheduledNotification(
          id: mapKey.hashCode,
          scheduleIds: timeToMeds[mapKey]!
              .map((e) => int.parse(e['scheduleId']!))
              .toList(),
          title: 'Medication Reminder',
          body: formatMedicationInfo(timeToMeds[mapKey]!),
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

            'dosage': dosage, // or actual dosage if available
          }));

      print("Scheduling $medName for $mapKey at $time");
    });
  }

  static Future<void> deleteSchedulesByMedicationName(String medName) async {
    final prefs = await SharedPreferences.getInstance();

    final timeMap = await NotificationStore.getTimeToMeds();

    List<List<String>> toBeDeleted = [];

    print('🧼 Deleting all schedules for medication: $medName');

    print('Current schedules: $timeMap');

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
      await NotificationStore.removeSchedule(
          entry[0], entry[1], medName, entry[2]);
    }

    print('🧼 Deleted all schedules for medication: $medName');

    NotificationStore.printSchedules();
  }

  static void scheduleMedication(
      String scheduleId, String name, String timeStr, String dayStr,
      {String? endDate, String? dosage}) {
    final parts = timeStr.split(':'); // HH:mm:ss

    final now = DateTime.now();

    DateTime scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    final targetWeekday = getWeekdayNumber(dayStr); // 1-7

    if (scheduledTime.weekday != targetWeekday || scheduledTime.isBefore(now)) {
      // Move to the next occurrence of targetWeekday

      int daysUntilTarget = (targetWeekday - scheduledTime.weekday) % 7;

      if (daysUntilTarget == 0) {
        daysUntilTarget = 7; // today has already passed, so jump to next week
      }

      scheduledTime = scheduledTime.add(Duration(days: daysUntilTarget));
    }

    final key = "$dayStr ${parts[0]}:${parts[1]}";

    _scheduleMedication(
      scheduleId: scheduleId,
      time: scheduledTime,
      medName: name,
      mapKey: key,
      endDate: endDate,
      dosage: dosage,
    );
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

  static Future<void> cleanupExpiredSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final now = DateTime.now();

    final Set<String> expiredMedNames = {};

    // ✅ First pass: collect expired medication names only
    for (final key in keys) {
      if (!key.startsWith('schedule_meta_')) continue;

      final metaRaw = prefs.getString(key);
      if (metaRaw == null) continue;

      try {
        final meta = jsonDecode(metaRaw);
        final endDateStr = meta['end_date'];
        final medName = meta['med_name'];

        if (endDateStr == null || endDateStr.isEmpty) continue;

        final endDate = DateTime.tryParse(endDateStr);
        if (endDate != null && now.isAfter(endDate)) {
          expiredMedNames.add(medName); // ✅ collect for 2nd pass
        }
      } catch (e) {
        print('⚠️ Failed to decode or parse metadata for $key: $e');
      }
    }

    // ✅ Second pass: delete each medication completely
    for (final medName in expiredMedNames) {
      print('🧹 Cleaning expired medication: $medName');
      await deleteSchedulesByMedicationName(medName);
    }

    print('✅ Expired schedule cleanup complete!');
  }
}
