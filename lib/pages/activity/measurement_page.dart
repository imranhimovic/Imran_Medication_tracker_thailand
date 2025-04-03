import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/widgets/custom_cards.dart';
import 'package:medicine_tracker/widgets/custom_measurement_text.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'add_activity_page.dart'; // Import the AddActivityPage

class MeasurementPage extends StatefulWidget {
  final int elderlyId;

  MeasurementPage({required this.elderlyId});

  @override
  _MeasurementPageState createState() => _MeasurementPageState();
}

class _MeasurementPageState extends State<MeasurementPage> {
  Map<String, dynamic>? mostRecentBP;
  Map<String, dynamic>? mostRecentSugar;
  Map<String, dynamic>? nextBPReminder;
  Map<String, dynamic>? nextSugarReminder;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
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

      // Initialize variables for API responses
      Map<String, dynamic>? bpData;
      Map<String, dynamic>? sugarData;
      List<dynamic>? nextBPData;
      List<dynamic>? nextSugarData;

      // Fetch BP History
      try {
        final bpResponse = await http.get(
          Uri.parse(
              'http://54.254.89.173:80/api/blood_pressure_history/${widget.elderlyId}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (bpResponse.statusCode == 200) {
          bpData = jsonDecode(bpResponse.body);
          print('BP History Response: $bpData');
          setState(() {
            mostRecentBP = getMostRecentRecord(bpData?['history']);
          });
        } else {
          print('Failed to fetch BP history: ${bpResponse.statusCode}');
        }
      } catch (e) {
        print('Error fetching BP history: $e');
      }

      // Fetch Sugar History
      try {
        final sugarResponse = await http.get(
          Uri.parse(
              'http://54.254.89.173:80/api/blood_sugar_history/${widget.elderlyId}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (sugarResponse.statusCode == 200) {
          sugarData = jsonDecode(sugarResponse.body);
          print('Sugar History Response: $sugarData');
          setState(() {
            mostRecentSugar = getMostRecentRecord(sugarData?['history']);
          });
        } else {
          print('Failed to fetch Sugar history: ${sugarResponse.statusCode}');
        }
      } catch (e) {
        print('Error fetching Sugar history: $e');
      }

      // Fetch Next BP Reminder
      try {
        final nextBPResponse = await http.get(
          Uri.parse(
              'http://54.254.89.173:80/api/blood_pressure/reminders/${widget.elderlyId}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (nextBPResponse.statusCode == 200) {
          nextBPData = jsonDecode(nextBPResponse.body);
          print('Next BP Reminder Response: $nextBPData');
          setState(() {
            nextBPReminder = getNextImmediateReminder(nextBPData!);
          });
        } else {
          print(
              'Failed to fetch Next BP Reminder: ${nextBPResponse.statusCode}');
        }
      } catch (e) {
        print('Error fetching Next BP Reminder: $e');
      }

      // Fetch Next Sugar Reminder
      try {
        final nextSugarResponse = await http.get(
          Uri.parse(
              'http://54.254.89.173:80/api/blood_sugar/reminders/${widget.elderlyId}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (nextSugarResponse.statusCode == 200) {
          nextSugarData = jsonDecode(nextSugarResponse.body);
          print('Next Sugar Reminder Response: $nextSugarData');
          setState(() {
            nextSugarReminder = getNextImmediateReminder(nextSugarData!);
          });
        } else {
          print(
              'Failed to fetch Next Sugar Reminder: ${nextSugarResponse.statusCode}');
        }
      } catch (e) {
        print('Error fetching Next Sugar Reminder: $e');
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

  // Get the most recent record from the history
  Map<String, dynamic>? getMostRecentRecord(Map<String, dynamic> history) {
    if (history.isEmpty) return null;

    // Sort the date keys
    final sortedDates = history.keys.toList()..sort();

    // Get the last date key
    final lastDateKey = sortedDates.last;

    // Get the list of records for the last date key
    final lastDateRecords = history[lastDateKey];

    // Return the last record of the last date key
    return lastDateRecords.isNotEmpty ? lastDateRecords.last : null;
  }

  // Get the next immediate reminder from a list of reminders
  Map<String, dynamic>? getNextImmediateReminder(List<dynamic> reminders) {
    DateTime now = DateTime.now();
    DateTime? closestTime;
    Map<String, dynamic>? nextReminder;

    for (var reminder in reminders) {
      DateTime? reminderDateTime = parseReminderDateTime(
          reminder['scheduled_day'], reminder['scheduled_time']);

      if (reminderDateTime != null && reminderDateTime.isAfter(now)) {
        if (closestTime == null || reminderDateTime.isBefore(closestTime)) {
          closestTime = reminderDateTime;
          nextReminder = reminder;
        }
      }
    }
    return nextReminder;
  }

  // Parse the reminder's day and time into a DateTime object
  DateTime? parseReminderDateTime(String day, String time) {
    Map<String, int> daysOfWeek = {
      'Monday': 1,
      'Tuesday': 2,
      'Wednesday': 3,
      'Thursday': 4,
      'Friday': 5,
      'Saturday': 6,
      'Sunday': 7
    };

    DateTime now = DateTime.now();
    int? targetDay = daysOfWeek[day];

    if (targetDay == null) return null;

    int daysToAdd = (targetDay - now.weekday) % 7;
    if (daysToAdd < 0) daysToAdd += 7;

    DateTime scheduledDate = now.add(Duration(days: daysToAdd));
    List<String> timeParts = time.split(':');

    return DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
        int.parse(timeParts[2]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Measurements'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              physics:
                  const NeverScrollableScrollPhysics(), // 🚫 disables inner scroll
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mostRecentBP != null)
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Blood Pressure',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text('(On ${mostRecentBP!['timestamp']})'),
                            // Text('Status: ${mostRecentBP!['status']}'),
                            Center(
                              child: Column(
                                children: [
                                  CustomMeasurementText(value: mostRecentBP!['systolic'], label: 'SYS'),
                                  CustomMeasurementText(value: mostRecentBP!['diastolic'], label: 'DIA'),
                                  CustomMeasurementText(value: mostRecentBP!['pulse'], label: 'PUL'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (mostRecentSugar != null)
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Blood Sugar',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text('(On${mostRecentSugar!['timestamp']})'),
                            Center(
                              child: Column(
                                children: [
                                  CustomMeasurementText(value: mostRecentSugar!['sugar_level'], label: 'mg/dl'),
                                ],
                              ),
                            ),
                            // Text('Status: ${mostRecentSugar!['status']}'),
                          ],
                        ),
                      ),
                    ),
                  if (nextBPReminder != null)
                    CustomMedicationCard(
                      name: 'Next Blood Pressure Reminder',
                      dosage: '',
                      time: 'On ${nextBPReminder!['scheduled_day']} at ${nextBPReminder!['scheduled_time']}',
                      tagText: 'Check Blood Pressure Level',
                      assetImage: 'assets/images/default_blood_pressure2.png',
                    )
                    // Card(
                    //   elevation: 4,
                    //   margin: EdgeInsets.symmetric(vertical: 8),
                    //   child: Padding(
                    //     padding: const EdgeInsets.all(16.0),
                    //     child: Column(
                    //       crossAxisAlignment: CrossAxisAlignment.start,
                    //       children: [
                    //         Text(
                    //           'Next Blood Pressure Reminder',
                    //           style: TextStyle(
                    //               fontSize: 18, fontWeight: FontWeight.bold),
                    //         ),
                    //         SizedBox(height: 8),
                    //         Text(
                    //             'Scheduled Day: ${nextBPReminder!['scheduled_day']}'),
                    //         Text(
                    //             'Scheduled Time: ${nextBPReminder!['scheduled_time']}'),
                    //       ],
                    //     ),
                    //   ),
                    // )
                  else
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text('No Blood Pressure Reminder Found'),
                        trailing: IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddActivityPage(
                                    elderlyId: widget.elderlyId),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  if (nextSugarReminder != null)
                    CustomMedicationCard(
                      name: 'Next Blood Sugar Reminder',
                      dosage: '',
                      time: 'On ${nextSugarReminder!['scheduled_day']} at ${nextSugarReminder!['scheduled_time']}',
                      tagText: 'Check Blood Sugar Level',
                      assetImage: 'assets/images/default_blood_sugar2.png',
                    )
                    // Card(
                    //   elevation: 4,
                    //   margin: EdgeInsets.symmetric(vertical: 8),
                    //   child: Padding(
                    //     padding: const EdgeInsets.all(16.0),
                    //     child: Column(
                    //       crossAxisAlignment: CrossAxisAlignment.start,
                    //       children: [
                    //         Text(
                    //           'Next Blood Sugar Reminder',
                    //           style: TextStyle(
                    //               fontSize: 18, fontWeight: FontWeight.bold),
                    //         ),
                    //         SizedBox(height: 8),
                    //         Text(
                    //             'On ${nextSugarReminder!['scheduled_day']} at ${nextSugarReminder!['scheduled_time']}'),
                    //       ],
                    //     ),
                    //   ),
                    // )
                  else
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text('No Blood Sugar Reminder Found'),
                        trailing: IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddActivityPage(
                                    elderlyId: widget.elderlyId),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
