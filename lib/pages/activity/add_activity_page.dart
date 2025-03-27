import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AddActivityPage extends StatefulWidget {
  final int elderlyId;

  AddActivityPage({required this.elderlyId});

  @override
  _AddActivityPageState createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  // Controllers for input fields
  final TextEditingController activityTypeController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController dayController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  bool isLoading = false;

  // Function to add an activity
  Future<void> addActivity() async {
    final activityType = activityTypeController.text;

    if (activityType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter an activity type')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      // Send activity_type to the server
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/activity/elderly/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'activity_type': activityType,
        }),
      );

      print('Response Status Code (Add Activity): ${response.statusCode}');
      print('Response Body (Add Activity): ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final activityId = data['activity_id'];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Activity added successfully')),
        );

        // Proceed to create a schedule for the activity
        createActivitySchedule(activityId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add activity')),
        );
      }
    } catch (e) {
      print('Error occurred while adding activity: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Function to create a schedule for the activity
  Future<void> createActivitySchedule(int activityId) async {
    final startDate = startDateController.text;
    final endDate = endDateController.text;
    final day = dayController.text;
    final time = timeController.text;

    if (startDate.isEmpty || day.isEmpty || time.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      // Send schedule details to the server
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/schedule/activity/$activityId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'elderly_id': widget.elderlyId,
          'start_date': startDate,
          'end_date': endDate.isEmpty ? null : endDate,
          'day': day,
          'time': time,
        }),
      );

      print('Response Status Code (Create Schedule): ${response.statusCode}');
      print('Response Body (Create Schedule): ${response.body}');

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Schedule created successfully')),
        );

        // Clear input fields
        clearFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create schedule')),
        );
      }
    } catch (e) {
      print('Error occurred while creating schedule: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Function to clear input fields
  void clearFields() {
    activityTypeController.clear();
    startDateController.clear();
    endDateController.clear();
    dayController.clear();
    timeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Activity'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Activity Type Input
                  TextField(
                    controller: activityTypeController,
                    decoration: InputDecoration(labelText: 'Activity Type'),
                  ),
                  SizedBox(height: 16),

                  // Start Date Input
                  TextField(
                    controller: startDateController,
                    decoration:
                        InputDecoration(labelText: 'Start Date (YYYY-MM-DD)'),
                  ),
                  SizedBox(height: 16),

                  // End Date Input
                  TextField(
                    controller: endDateController,
                    decoration:
                        InputDecoration(labelText: 'End Date (YYYY-MM-DD)'),
                  ),
                  SizedBox(height: 16),

                  // Day Input
                  TextField(
                    controller: dayController,
                    decoration:
                        InputDecoration(labelText: 'Day (e.g., Monday)'),
                  ),
                  SizedBox(height: 16),

                  // Time Input
                  TextField(
                    controller: timeController,
                    decoration: InputDecoration(labelText: 'Time (HH:MM:SS)'),
                  ),
                  SizedBox(height: 16),

                  // Submit Button
                  ElevatedButton(
                    onPressed: addActivity,
                    child: Text('Add Activity'),
                  ),
                ],
              ),
            ),
    );
  }
}
