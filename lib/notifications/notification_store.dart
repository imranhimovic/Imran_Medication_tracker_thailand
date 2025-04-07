import 'package:medicine_tracker/notifications/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NotificationStore {
  static const _scheduledKey = 'scheduled_ids';
  static const _timeToMedsKey = 'time_to_med_map';

  static Future<Set<String>> getScheduledIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_scheduledKey)?.toSet() ?? {};
  }

  static Future<void> addScheduledId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getScheduledIds();
    current.add(id);
    await prefs.setStringList(_scheduledKey, current.toList());
  }

  static Future<Map<String, List<String>>> getTimeToMeds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_timeToMedsKey);
    if (raw == null) return {};

    final decodedMap = Map<String, dynamic>.from(
      jsonDecode(Uri.decodeComponent(raw)),
    );

    // Safely convert dynamic values to List<String>
    Map<String, List<String>> result = {};
    decodedMap.forEach((key, value) {
      if (value is List) {
        result[key] = List<String>.from(value.map((item) => item.toString()));
      }
    });

    return result;
  }

  static void printSchedules() {
    getScheduledIds().then((ids) {
      print('Scheduled IDs: $ids');
    });
    getTimeToMeds().then((meds) {
      print('Scheduled medications: $meds');
    });
  }

  static Future<void> saveTimeToMeds(Map<String, List<String>> newData) async {
    final prefs = await SharedPreferences.getInstance();

    // Load current data
    final existingRaw = prefs.getString(_timeToMedsKey);
    Map<String, List<String>> existingData = {};

    if (existingRaw != null) {
      final decoded = jsonDecode(Uri.decodeComponent(existingRaw));
      existingData = Map<String, List<String>>.from(
        decoded.map((key, value) => MapEntry(key, List<String>.from(value))),
      );
    }

    // Merge: add or append items from newData
    newData.forEach((key, valueList) {
      if (existingData.containsKey(key)) {
        final currentList = existingData[key]!;
        for (final item in valueList) {
          if (!currentList.contains(item)) {
            currentList.add(item);
          }
        }
      } else {
        existingData[key] = List.from(valueList);
      }
    });

    // Save back
    final encoded = Uri.encodeComponent(jsonEncode(existingData));
    await prefs.setString(_timeToMedsKey, encoded);

    print('✅ [safe] Saved merged time-to-meds: $existingData');
  }

  static Future<void> removeSchedule(
      String scheduleId, String time, String medName) async {
    final prefs = await SharedPreferences.getInstance();

    // Remove from ID list
    final ids = await getScheduledIds();
    ids.remove(scheduleId);
    await prefs.setStringList(_scheduledKey, ids.toList());

    // Remove med name from time slot
    final timeMap = await getTimeToMeds();
    final medsAtTime = timeMap[time];
    if (medsAtTime != null) {
      medsAtTime.remove(medName);
      if (medsAtTime.isEmpty) {
        timeMap.remove(time);
        await NotificationService.cancelScheduledNotification(time.hashCode);
      } else {
        timeMap[time] = medsAtTime;
      }
      await saveTimeToMeds(timeMap);
    }

    print('🧹 Schedule removed: $scheduleId for $medName at $time');
  }
}
