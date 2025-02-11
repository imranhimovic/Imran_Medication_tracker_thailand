import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  final String baseUrl = "http://54.254.89.173";

  Future<List<User>> fetchUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);

      print("🔍 API Response: $jsonResponse"); // Debugging

      return jsonResponse
          .map<User>((user) => User.fromJson(user)) // Explicitly cast as <User>
          .toList();
    } else {
      throw Exception('Failed to load users');
    }
  }}
