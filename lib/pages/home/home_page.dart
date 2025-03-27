import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'package:medicine_tracker/pages/activity/add_activity_page1.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../history/medication_history_calendar.dart';
import '../medication/add_medication_page.dart';
import '../activity/add_activity_page.dart';
import '../settings/settings_page.dart';
import '../medication/current_medication_page.dart';
import '../../widgets/custom_buttons.dart';
import '../../widgets/custom_cards.dart';
import '../../widgets/live_time_text.dart';
import '../activity/measurement_page.dart';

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

      final response = await http.get(
        Uri.parse(
            'http://54.254.89.173:80/api/medication/reminders/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => medications = data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch medications')),
        );
      }
    } catch (e) {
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

  // Navigate to Add Activity Page
  Future<void> navigateToAddActivity() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityPage1(elderlyId: widget.elderlyId),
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
            body: Stack(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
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
                          dateToday,
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const LiveTimeText(),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => CurrentMedicationPage(
                                  elderlyId: widget.elderlyId,
                                ),
                              );
                            },
                            child: const Text(
                              'View More',
                              style: TextStyle(
                                fontSize: 12,
                                decoration: TextDecoration.underline,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : medications.isEmpty
                                  ? const Center(
                                      child: Text('No medications found'))
                                  : ListView(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      children: [
                                        ...medications.take(3).map((med) {
                                          return CustomMedicationCard(
                                            name: med['medication_name'] ??
                                                'Unknown',
                                            dosage: med['dosage'] ?? 'N/A',
                                            time:
                                                med['scheduled_time'] ?? 'N/A',
                                            tagText:
                                                med['note'] ?? 'Before eat',
                                            imageUrl: med['image_url'] ?? '',
                                          );
                                        }).toList(),
                                        const SizedBox(height: 60),
                                      ],
                                    ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          MeasurementPage(elderlyId: widget.elderlyId),
          // Calendar Page
          MedicationHistoryPage(elderlyId: widget.elderlyId),

          // Settings Page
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
}
