// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/globals.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../history/medication_history_calendar.dart';
import '../medication/add_medication_page.dart';
import '../settings/settings_page.dart';
import '../medication/current_medication_page.dart';
import '../../widgets/custom_buttons.dart';
import '../../widgets/custom_cards.dart';
import '../../widgets/live_time_text.dart';
import '../activity/measurement_page.dart';
import '../medication/view_all_medication_page.dart';
import '../activity/add_activity_page.dart';
import 'past_home_page.dart';
import 'package:medicine_tracker/main.dart';
import '../activity/main_activity.dart';

class HomePage extends StatefulWidget {
  final int elderlyId;

  const HomePage({super.key, required this.elderlyId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  List<dynamic> medications = [];
  bool isLoading = true;
  bool showPastView = false;

  @override
  void initState() {
    super.initState();
    fetchMedications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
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
        setState(() => isLoading = false);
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
          setState(() => medications = data);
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

  Widget _buildToggleButton(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.blue,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isActive ? Colors.grey[800] : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayMedications() {
    final today = DateTime.now();
    final todayWeekday = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ][today.weekday - 1];

    final todayMedications = medications
        .where((med) =>
            med['scheduled_day'] == todayWeekday &&
            med['scheduled_time'] != null)
        .toList();

    todayMedications.sort((a, b) {
      final timeA = a['scheduled_time'] as String;
      final timeB = b['scheduled_time'] as String;
      return timeA.compareTo(timeB);
    });

    final topThree = todayMedications.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Expanded(
            child: topThree.isEmpty
                ? const Center(
                    child: Text('No medications scheduled for today'))
                : ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: topThree.length,
                    itemBuilder: (context, index) {
                      final med = topThree[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == topThree.length - 1 ? 0 : 4,
                        ),
                        child: CustomMedicationCard(
                          name: med['medication_name'] ?? 'Unknown',
                          dosage: med['dosage'] ?? 'N/A',
                          time: med['scheduled_time'] ?? 'N/A',
                          tagText: med['mealTiming'] ?? 'Before eat',
                          imageUrl: med['image_url'] ?? '',
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: CustomPrimaryButton(
              text: 'View More',
              onPressed: () async {
                if (showPastView) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PastHomePage(elderlyId: widget.elderlyId),
                    ),
                  );
                } else {
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        CurrentMedicationPage(elderlyId: widget.elderlyId),
                  );

                  if (result == true) {
                    await Future.delayed(const Duration(milliseconds: 300));
                    fetchMedications();
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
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
  }

  Future<void> navigateToViewAllMedication() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ViewAllMedicationPage(elderlyId: widget.elderlyId),
      ),
    );

    if (result == true) {
      fetchMedications();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateToday = DateFormat('EEE, dd MMM').format(DateTime.now());

    return Scaffold(
      body: PageView(
        scrollDirection: Axis.vertical,
        children: [
          // Page 1 – Medication Dashboard
          Scaffold(
            body: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Medicine',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateToday,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const LiveTimeText(),
                    const SizedBox(height: 0),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        width: 140,
                        height: 35,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            _buildToggleButton(
                              'Next',
                              !showPastView,
                              () => setState(() => showPastView = false),
                            ),
                            _buildToggleButton(
                              'Missed',
                              showPastView,
                              () => setState(() => showPastView = true),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              children: [
                                if (!showPastView)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: IconButton(
                                      icon: const Icon(Icons.refresh),
                                      tooltip: 'Reload medications',
                                      onPressed: fetchMedications,
                                    ),
                                  ),
                                Expanded(
                                  child: showPastView
                                      ? PastHomePage(
                                          elderlyId: widget.elderlyId)
                                      : _buildTodayMedications(),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ✅ Page 2 – Activity Dashboard
          MainActivityPage(elderlyId: widget.elderlyId),

          // Page 3 – Measurements
          MeasurementPage(elderlyId: widget.elderlyId),

          // Page 4 – Medication History
          MedicationHistoryPage(elderlyId: widget.elderlyId),

          // Page 5 – Settings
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
        navigateToViewAllMedication: navigateToViewAllMedication,
      ),
    );
  }
}
