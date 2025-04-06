import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AddActivityPage extends StatefulWidget {
  final int elderlyId;

  const AddActivityPage({super.key, required this.elderlyId});

  @override
  _AddActivityPageState createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  // Controllers for Blood Pressure inputs
  final TextEditingController systolicController = TextEditingController();
  final TextEditingController diastolicController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();

  // Controller for Blood Sugar input
  final TextEditingController sugarLevelController = TextEditingController();

  // Schedule ID (replace with actual schedule ID from backend)
  late final int scheduleId; // Example schedule ID

  // Function to submit Blood Pressure data
  Future<void> submitBloodPressure() async {
    final systolic = systolicController.text;
    final diastolic = diastolicController.text;
    final pulse = pulseController.text;

    if (systolic.isEmpty || diastolic.isEmpty || pulse.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all Blood Pressure fields')),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/history/blood_pressure'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'schedule_id': scheduleId,
          'systolic': int.parse(systolic),
          'diastolic': int.parse(diastolic),
          'pulse': int.parse(pulse),
          'status': 'Performed',
        }),
      );

      print(response.statusCode);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Blood Pressure submitted successfully')),
        );
        clearBloodPressureFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit Blood Pressure')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  // Function to submit Blood Sugar data
  Future<void> submitBloodSugar() async {
    final sugarLevel = sugarLevelController.text;

    if (sugarLevel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in the Blood Sugar field')),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/history/blood_sugar'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'schedule_id': scheduleId,
          'sugar_level': int.parse(sugarLevel),
          'status': 'Performed',
        }),
      );

      print(response.statusCode);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Blood Sugar submitted successfully')),
        );
        clearBloodSugarField();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit Blood Sugar')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  // Clear Blood Pressure input fields
  void clearBloodPressureFields() {
    systolicController.clear();
    diastolicController.clear();
    pulseController.clear();
  }

  // Clear Blood Sugar input field
  void clearBloodSugarField() {
    sugarLevelController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Activity'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Blood Pressure Card
            Card(
              elevation: 4,
              margin: EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Blood Pressure',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: systolicController,
                      decoration: InputDecoration(labelText: 'Systolic'),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: diastolicController,
                      decoration: InputDecoration(labelText: 'Diastolic'),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: pulseController,
                      decoration: InputDecoration(labelText: 'Pulse'),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: submitBloodPressure,
                      child: Text('Submit Blood Pressure'),
                    ),
                  ],
                ),
              ),
            ),

            // Blood Sugar Card
            Card(
              elevation: 4,
              margin: EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Blood Sugar',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: sugarLevelController,
                      decoration: InputDecoration(labelText: 'Sugar Level'),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: submitBloodSugar,
                      child: Text('Submit Blood Sugar'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}