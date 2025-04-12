import 'package:medicine_tracker/notifications/notification_helpers.dart';
import 'package:medicine_tracker/notifications/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NotificationStore {
  static const _timeToMedsKey = 'time_to_med_map';

  static Future<Map<String, List<Map<String, String>>>> getTimeToMeds() async {
    // Retrieve the time-to-meds map from SharedPreferences
    // Example format:
    /*
        {
        "Monday 08:00": [
                          { "scheduleId": "12345", "medName": "Paracetamol" },
                          { "scheduleId": "67890", "medName": "Aspirin" }
                        ],
        }
    */
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_timeToMedsKey);
    if (raw == null) return {};

    final decodedMap = Map<String, dynamic>.from(
      jsonDecode(Uri.decodeComponent(raw)),
    );

    final Map<String, List<Map<String, String>>> result = {};

    decodedMap.forEach((key, value) {
      if (value is List) {
        result[key] = value.map<Map<String, String>>((item) {
          return Map<String, String>.from(item);
        }).toList();
      }
    });

    return result;
  }

  static void printSchedules() {
    getTimeToMeds().then((meds) {
      print('Scheduled medications: $meds');
    });
  }

  static Future<void> saveTimeToMeds(
      Map<String, List<Map<String, String>>> newData) async {
    // Saving the schedule time : [medication names] in shared preferences
    final prefs = await SharedPreferences.getInstance();

    // Load current data
    Map<String, List<Map<String, String>>> existingData = await getTimeToMeds();

    // Merge: add or append items from newData
    // day time : [schedule info]
    newData.forEach((key, valueList) {
      if (existingData.containsKey(key)) {
        final currentList = existingData[key]!;
        for (final item in valueList) {
          // item is like {"scheduleId": "12345", "medName": "Paracetamol"}
          if (!currentList.any((e) => e['scheduleId'] == item['scheduleId'])) {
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

  static Future<void> removeSchedule(String scheduleId, String time,
      String medName, String scheduledTime) async {
    final prefs = await SharedPreferences.getInstance();

    // Remove med name from time slot
    final timeMap = await getTimeToMeds();
    final medsAtTime = timeMap[time];
    if (medsAtTime != null) {
      medsAtTime.removeWhere((entry) =>
          entry['scheduleId'] == scheduleId && entry['medName'] == medName);

      print("removed $medName from $time: $medsAtTime");
      print(medsAtTime);
      await NotificationService.cancelScheduledNotification(time.hashCode);
      if (medsAtTime.isEmpty) {
        timeMap.remove(time);
      } else {
        timeMap[time] = medsAtTime;
        final parsedTime = DateTime.tryParse(scheduledTime) ?? DateTime.now();
        await NotificationService.showScheduledNotification(
          id: time.hashCode,
          scheduleIds:
              medsAtTime.map((e) => int.parse(e['scheduleId']!)).toList(),
          title: 'Medication Reminder',
          body: formatMedicationInfo(medsAtTime),
          dateTime: parsedTime, // or the next scheduled time
          snoozeCount: 1,
          isRecurring: true,
        );
      }
      await prefs.setString(
        _timeToMedsKey,
        Uri.encodeComponent(jsonEncode(timeMap)),
      );
    }

    print('🧹 Schedule removed: $scheduleId for $medName at $time');
  }
}
