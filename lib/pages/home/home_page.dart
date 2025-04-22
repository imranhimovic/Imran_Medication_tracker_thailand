import 'dart:math';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../services/database_helper.dart';
import '../../widgets/buttons/send_otp_button.dart';
import '../../widgets/buttons/view_more.dart';
import '../history/medication_history_calendar.dart';
import '../medication/add_medication_page.dart';
import '../settings/settings_page.dart';
import '../medication/current_medication_page.dart';
import '../../widgets/live_time_text.dart';
import '../activity/measurement_page.dart';
import '../medication/view_all_medication_page.dart';
import '../activity/add_activity_page.dart';
import '../../widgets/widgets.dart';
import '../home/past_home_page.dart';
import '../medication/missed_medication_page.dart';
import '../../notifications/schedule_manager.dart';

class HomePage extends StatefulWidget {
  final int elderlyId;

  const HomePage({super.key, required this.elderlyId});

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

  Future<List> _loadMedicationsWithImages() async {
    for (var med in medications) {
      final imagePath =
          await MedicationDatabaseHelper().getImagePath(med['medication_name']);
      med['image_path'] =
          imagePath; // Add the image path to the medication object
    }
    return medications;
  }

  Future<void> fetchMedications() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final url =
          'http://54.254.89.173:80/api/medication/reminders/${widget.elderlyId}';
      print('Fetching medications from URL: $url');
      print('Authorization token: $token');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isEmpty) {
          print('No medications found for elderlyId: ${widget.elderlyId}');
          setState(() => medications = []);
        } else {

          for (final med in data) {
          ScheduleManager.scheduleMedication(
            med['schedule_id'].toString(),
            med['medication_name'],
            med['scheduled_time'],
            med['scheduled_day'],
            endDate: med['end_date'],
            dosage: med['dosage'],
          );
        }


          setState(() => medications = data);
          await _loadMedicationsWithImages(); // Load images for medications
        }
      } else if (response.statusCode == 404) {
        print(
            'No medication schedules found for elderlyId: ${widget.elderlyId}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('No medications found for ${widget.elderlyId}')),
        );
      } else {
        print('Failed to fetch medications: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to fetch medications for ${widget.elderlyId}')),
        );
      }
    } catch (e) {
      print('Error fetching medications: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> navigateToAddMedication() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicationPage1(elderlyId: widget.elderlyId),
      ),
    );

    if (result == true) fetchMedications();
  }

  Future<void> navigateToAddActivity() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityPage(elderlyId: widget.elderlyId),
      ),
    );
    print('elderly id sent is: ${widget.elderlyId}');
  }

  Future<void> navigateToViewAllMedication() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ViewAllMedicationPage(elderlyId: widget.elderlyId),
      ),
    );
  }

  Future<void> navigateToMissedMedicationPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MissedMedicationPage(elderlyId: widget.elderlyId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateToday = DateFormat('EEE, dd MMM').format(DateTime.now());
    final todayWeekday = DateFormat('EEEE').format(DateTime.now());

    // Filter medications for today and upcoming
    final todayMeds = medications
        .where((med) => med['scheduled_day'] == todayWeekday)
        .toList();
    final upcomingMeds = medications
        .where((med) => _isUpcomingMed(med['scheduled_day'], todayWeekday))
        .toList();

    // Combine "Today" and "Upcoming" medications, prioritizing "Today"
    final combinedMeds = [
      ...todayMeds.take(3),
      ...upcomingMeds.take(max(0, 3 - todayMeds.length))
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: PageView(
        scrollDirection: Axis.vertical,
        children: [
          // Medication Page
          Scaffold(
            backgroundColor: Colors.grey.shade100,
            body: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric( horizontal: 8, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Container(
                      width: double.infinity,

                      decoration: BoxDecoration(
                        color: const Color(0xFFD7CCC8),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),// Soft brown background
                      ),),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  dateToday,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const LiveTimeText(), // Make sure this also matches font style
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Hello, Khun $globalElderlyFirstName',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,

                              ),
                            ),
                            const SizedBox(height: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Your Medicine Today',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                ViewMoreButton(elderlyId: widget.elderlyId),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Cards Section
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Flexible(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // === Today Section ===
                              const Text(
                                "Today",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              if (todayMeds.isNotEmpty) ...[
                                ...todayMeds.take(3).map((med) =>
                                    CustomMedicationCard(
                                      name: med['medication_name'] ?? 'Unknown',
                                      quantity: med['quantity'] ?? 'N/A',
                                      modeOfIntake:
                                          med['mode_of_intake'] ?? 'N/A',
                                      time: med['scheduled_time'] ?? 'N/A',
                                      tagText: med['mealTiming'] ?? 'Before eat',
                                      imageUrl: med[
                                          'image_path'],
                                      dosage: med['dosage'] ?? "none"// Use local image path
                                    )),
                              ] else ...[
                                Center(
                                  child: Text(
                                    "No medicines for today",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )                            ],

                              const SizedBox(height: 4),

                              // === Upcoming Section ===
                              if (todayMeds.length < 3 &&
                                  upcomingMeds.isNotEmpty) ...[
                                const Text(
                                  "Upcoming",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 10),
                                ...upcomingMeds
                                    .take(3 - todayMeds.length)
                                    .map((med) => CustomMedicationCard(
                                          name:
                                              med['medication_name'] ?? 'Unknown',
                                          quantity: med['quantity'] ?? 'N/A',
                                          modeOfIntake:
                                              med['mode_of_intake'] ?? 'N/A',
                                          time: med['scheduled_time'] ?? 'N/A',
                                          tagText:
                                              med['mealTiming'] ?? 'Before eat',
                                          imageUrl: med[
                                              'image_path'], // Use local image path
                                  dosage: med['dosage'],
                                        )),
                              ] else if (todayMeds.length < 3 &&
                                  upcomingMeds.isEmpty) ...[
                                const Text(
                                  "Upcoming",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: Text(
                                    "No upcoming medicines",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Other Pages...
          MeasurementPage(elderlyId: widget.elderlyId),
          MedicationHistoryPage(elderlyId: widget.elderlyId),
          SettingsPage(
            elderlyFirstName: globalElderlyFirstName.toString(),
            elderlyLastName: globalElderlyLastName.toString(),
            elderlyId: widget.elderlyId,
          ),
        ],
      ),
      floatingActionButton: CustomSpeedDial(
        elderlyId: widget.elderlyId,
        navigateToAddMedication: navigateToAddMedication,
        navigateToAddActivity: navigateToAddActivity,

      ),
    );
  }

  // Function to determine if the medication is upcoming based on day of the week
  bool _isUpcomingMed(String scheduledDay, String todayWeekday) {
    List<String> weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    int todayIndex = weekdays.indexOf(todayWeekday);
    int medIndex = weekdays.indexOf(scheduledDay);
    return medIndex > todayIndex;
  }
}
