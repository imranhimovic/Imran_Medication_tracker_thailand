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

  static Future<void> saveTimeToMeds(Map<String, List<String>> data) async {
    print('Saving time to meds in shared preferences: $data');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _timeToMedsKey, Uri.encodeComponent(jsonEncode(data)));
  }

  static void printCurrentScheduledMeds() async {
    final schedule = await getTimeToMeds();
    schedule.forEach((time, meds) {
      print('⏰ $time => ${meds.join(', ')}');
    });
  }
}
