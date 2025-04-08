import 'dart:convert';
import 'package:http/http.dart' as http;

class DataService {
  static const String baseUrl = 'http://54.254.89.173:80/api';

  Future<List<dynamic>> getMedications(int elderlyId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/medication/elderly/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch medications');
    }
  }

  Future<List<dynamic>> getBloodPressureReminders(int elderlyId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/blood_pressure/reminders/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch blood pressure reminders');
    }
  }

  Future<List<dynamic>> getBloodSugarReminders(int elderlyId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/blood_sugar/reminders/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch blood sugar reminders');
    }
  }
}
