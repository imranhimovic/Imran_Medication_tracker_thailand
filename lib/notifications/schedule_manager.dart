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
    final scheduledIds = await NotificationStore.getScheduledIds();

    // already scheduled? skip
    if (scheduledIds.contains(scheduleId)) {
      // print(
      // 'Already scheduled for $scheduleId at ${DateFormat.Hm().format(time)}');
      return;
    }

    final timeToMeds = await NotificationStore.getTimeToMeds();

    final List<String> medsAtThisTime =
        timeToMeds[mapKey] ?? List<String>.from(<String>[]);
    medsAtThisTime.add(medName);
    timeToMeds[mapKey] = medsAtThisTime;

    await NotificationStore.saveTimeToMeds(timeToMeds);

    await NotificationService.showScheduledNotification(
        id: int.parse(scheduleId),
        title: 'Medication Reminder',
        body: 'Take: ${medsAtThisTime.join(', ')}',
        dateTime: time,
        snoozeCount: 1);

    await NotificationStore.addScheduledId(scheduleId);

    // Save metadata for background cleanup
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'schedule_meta_$scheduleId',
        jsonEncode({
          'end_date': endDate, // or actual date if available
          'map_key': mapKey,
        }));

    print(
        "Scheduled notification for $scheduleId at ${DateFormat.Hm().format(time)}");
  }

  static Future<void> deleteSchedulesByMedicationName(String medName) async {
    final prefs = await SharedPreferences.getInstance();
    final scheduledIds = await NotificationStore.getScheduledIds();

    final idsToDelete = <String>[];
    final keysToClean = <String>{}; // 🆕 collect mapKeys to clean
    final timeMap = await NotificationStore.getTimeToMeds();

    // 1. Loop over all schedule IDs to find matching meta
    for (final id in scheduledIds) {
      final metaRaw = prefs.getString('schedule_meta_$id');
      if (metaRaw == null) continue;

      final meta = jsonDecode(metaRaw);
      final mapKey = meta['map_key'];

      if (mapKey == null) continue;
      if (!timeMap.containsKey(mapKey)) continue;

      final meds = timeMap[mapKey]!;
      if (meds.contains(medName)) {
        idsToDelete.add(id);
        keysToClean.add(mapKey); // 🆕 mark for cleanup
        await prefs.remove('schedule_meta_$id'); // remove metadata
      }
    }

    // 2. Cancel notifications and clean scheduled_ids
    for (final id in idsToDelete) {
      await NotificationService.cancelScheduledNotification(int.parse(id));
    }
    final updatedIds = scheduledIds.toSet()..removeAll(idsToDelete);
    await prefs.setStringList('scheduled_ids', updatedIds.toList());

    // 3. Clean up all time slots (once per key)
    for (final key in keysToClean) {
      final updated = List<String>.from(timeMap[key]!);
      updated.remove(medName);
      if (updated.isEmpty) {
        timeMap.remove(key);
      } else {
        timeMap[key] = updated;
      }
    }
    // 4. Save the updated timeMap back to SharedPreferences
    final encoded = Uri.encodeComponent(jsonEncode(timeMap));
    await prefs.setString("time_to_med_map", encoded);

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
