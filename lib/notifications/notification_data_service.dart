import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DataFetcher {
  // Fetch medication data
  Future<List<dynamic>> fetchMedications(int elderlyId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) {
      throw Exception('Authorization token not found');
    }

    final response = await http.get(
      Uri.parse('http://54.254.89.173:80/api/medication/elderly/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to fetch medications');
    }
  }

  // Fetch blood pressure data
  Future<Map<String, dynamic>> fetchBloodPressureData(int elderlyId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) {
      throw Exception('Authorization token not found');
    }

    final bpResponse = await http.get(
      Uri.parse('http://54.254.89.173:80/api/blood_pressure/reminders/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (bpResponse.statusCode == 200) {
      final bpData = jsonDecode(bpResponse.body);
      return bpData?.first ?? {};
    } else {
      throw Exception('Failed to fetch blood pressure data');
    }
  }

  // Fetch blood sugar data
  Future<Map<String, dynamic>> fetchBloodSugarData(int elderlyId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) {
      throw Exception('Authorization token not found');
    }

    final sugarResponse = await http.get(
      Uri.parse('http://54.254.89.173:80/api/blood_sugar/reminders/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (sugarResponse.statusCode == 200) {
      final sugarData = jsonDecode(sugarResponse.body);
      return sugarData?.first ?? {};
    } else {
      throw Exception('Failed to fetch blood sugar data');
    }
  }
}
