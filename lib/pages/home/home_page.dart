import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

import '../../widgets/custom_cards.dart';
import '../../widgets/custom_buttons.dart';
import '../../widgets/live_time_text.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import '../activity/add_activity_page.dart';
import '../activity/measurement_page.dart';
import '../history/medication_history_calendar.dart';
import '../medication/add_medication_page.dart';
import '../settings/settings_page.dart';
import '../medication/current_medication_page.dart';


class HomePage extends StatefulWidget {
  final int elderlyId;

  HomePage({required this.elderlyId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> medications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMedications();
  }

  // Function to fetch medications
  Future<void> fetchMedications() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Retrieve the token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token'); // Replace 'auth_token' with your key

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      // Make the HTTP GET request with the Authorization header
      final response = await http.get(
        Uri.parse('http://54.254.89.173:80/api/reminders/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Add the Authorization header
        },
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          medications = data;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch medications for ${widget.elderlyId}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Navigate to Add Medication Page
  Future<void> navigateToAddMedication() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicationPage(elderlyId: widget.elderlyId),
      ),
    );

    if (result == true) {
      fetchMedications(); // Refresh medications after adding a new one
    }
  }

  // Navigate to Add Activity Page
  Future<void> navigateToAddActivity() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityPage(elderlyId: widget.elderlyId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateToday = DateFormat('EEE, dd MMM').format(DateTime.now());

    return Scaffold(
      body: PageView(
        scrollDirection: Axis.vertical, // Elevator scroll design
        children: [
          // Medication List Page
          Scaffold(
            appBar: AppBar(
              title: Text('Home Page'),
            ),
            body: isLoading
                ? Center(child: CircularProgressIndicator())
                : medications.isEmpty
                ? Center(child: Text('No medications found for ${widget.elderlyId}'))
                : ListView.builder(
              physics: NeverScrollableScrollPhysics(), // Disable ListView scrolling
              shrinkWrap: true,
              itemCount: medications.length,
              itemBuilder: (context, index) {
                final medication = medications[index];
                return Card(
                  elevation: 4,
                  margin: EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Medicine Today',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w400),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          medication['medication_name'] ?? 'Unknown Medication',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Dosage: ${medication['dosage'] ?? 'N/A'}'),
                        Text('Time: ${medication['scheduled_time'] ?? 'N/A'}'),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          MeasurementPage(elderlyId: widget.elderlyId),
          // History Calendar Page
          MedicationHistoryPage(elderlyId: widget.elderlyId),

          // Settings Page
          SettingsPage(
            elderlyFirstName: globalElderlyFirstName.toString(),
            elderlyLastName: globalElderlyLastName.toString(),
            elderlyId: widget.elderlyId,
          ),

        ],
      ),
      floatingActionButton: SpeedDial(
        animatedIcon: AnimatedIcons.view_list, // Main FAB icon
        backgroundColor: Colors.blue,
        overlayColor: Colors.black,
        overlayOpacity: 0.5,
        spacing: 10, // Space between the main FAB and child FABs
        spaceBetweenChildren: 10, // Space between child FABs
        children: [
          // Add Medication Button
          SpeedDialChild(
            child: Icon(Icons.medication),
            label: 'Add Medication',
            backgroundColor: Colors.green,
            onTap: navigateToAddMedication, // Navigate to Add Medication Page
          ),
          // Add Activity Button
          SpeedDialChild(
            child: Icon(Icons.directions_run),
            label: 'Add Activity',
            backgroundColor: Colors.orange,
            onTap: navigateToAddActivity, // Navigate to Add Activity Page
          ),
        ],
      ),
    );
  }
}