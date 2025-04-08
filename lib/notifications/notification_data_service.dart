import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DataService {
  Future<List<dynamic>> fetchMedications(int elderlyId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('http://54.254.89.173:80/api/medication/elderly/$elderlyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data.where((med) {
          DateTime scheduledTime = DateTime.parse(med['time']);
          DateTime now = DateTime.now();
          return now.isBefore(scheduledTime.add(Duration(minutes: 2))) &&
              now.isAfter(scheduledTime.subtract(Duration(minutes: 2)));
        }).toList();
      } else {
        throw Exception('Failed to fetch medications');
      }
    } catch (e) {
      throw Exception('Error fetching medications: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchBloodPressureData(int elderlyId, String token) async {
    try {
      final bpResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_pressure/reminders/$elderlyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (bpResponse.statusCode == 200) {
        final bpData = jsonDecode(bpResponse.body);
        return bpData?.firstWhere((bpReminder) {
          DateTime scheduledTime = DateTime.parse(bpReminder['time']);
          DateTime now = DateTime.now();
          return now.isBefore(scheduledTime.add(Duration(minutes: 2))) &&
              now.isAfter(scheduledTime.subtract(Duration(minutes: 2)));
        }, orElse: () => null);
      } else {
        throw Exception('Failed to fetch blood pressure data');
      }
    } catch (e) {
      throw Exception('Error fetching Blood Pressure data: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchBloodSugarData(int elderlyId, String token) async {
    try {
      final sugarResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_sugar/reminders/$elderlyId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (sugarResponse.statusCode == 200) {
        final sugarData = jsonDecode(sugarResponse.body);
        return sugarData?.firstWhere((sugarReminder) {
          DateTime scheduledTime = DateTime.parse(sugarReminder['time']);
          DateTime now = DateTime.now();
          return now.isBefore(scheduledTime.add(Duration(minutes: 2))) &&
              now.isAfter(scheduledTime.subtract(Duration(minutes: 2)));
        }, orElse: () => null);
      } else {
        throw Exception('Failed to fetch blood sugar data');
      }
    } catch (e) {
      throw Exception('Error fetching Blood Sugar data: $e');
    }
  }
}
