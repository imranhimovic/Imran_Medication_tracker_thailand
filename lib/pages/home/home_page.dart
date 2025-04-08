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
import 'package:medicine_tracker/main.dart'; // adjust if `routeObserver` is in another file

class HomePage extends StatefulWidget {
  final int elderlyId;

  const HomePage({super.key, required this.elderlyId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  List<dynamic> medications = [];
  bool isLoading = true;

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
    // This is called when you return to HomePage from another screen
    print('📢 HomePage regained focus. Refetching...');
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
        setState(() => isLoading = false); // ← don't forget this!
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
        print('✅ Medication API response: $data');

        setState(() {
          medications = data;
        });
      } else {
        print('❌ API error ${response.statusCode}: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch medications')),
        );
      }
    } catch (e) {
      print('❌ Exception during fetch: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() => isLoading = false); // ✅ Always reset loading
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
      fetchMedications(); // ⬅️ Re-fetch meds on return from edit
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateToday = DateFormat('EEE, dd MMM').format(DateTime.now());

    return Scaffold(
      body: PageView(
        scrollDirection: Axis.vertical,
        children: [
          Scaffold(
            body: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Medicine Today',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateToday,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const LiveTimeText(),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          final result = await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => CurrentMedicationPage(
                                elderlyId: widget.elderlyId),
                          );

                          if (result == true) {
                            await Future.delayed(
                                const Duration(milliseconds: 300));
                            fetchMedications(); // ✅ Refresh after editing inside modal
                          }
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
                              : Builder(
                                  builder: (_) {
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
                                            med['scheduled_day'] ==
                                                todayWeekday &&
                                            med['scheduled_time'] != null)
                                        .toList();

                                    todayMedications.sort((a, b) {
                                      final timeA =
                                          a['scheduled_time'] as String;
                                      final timeB =
                                          b['scheduled_time'] as String;
                                      return timeA.compareTo(timeB);
                                    });

                                    final topThree =
                                        todayMedications.take(3).toList();

                                    return topThree.isEmpty
                                        ? const Center(
                                            child: Text(
                                                'No medications scheduled for today'))
                                        : ListView(
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            children: [
                                              ...topThree.map((med) {
                                                return CustomMedicationCard(
                                                  name:
                                                      med['medication_name'] ??
                                                          'Unknown',
                                                  dosage:
                                                      med['dosage'] ?? 'N/A',
                                                  time: med['scheduled_time'] ??
                                                      'N/A',
                                                  tagText: med['mealTiming'] ??
                                                      'Before eat',
                                                  imageUrl:
                                                      med['image_url'] ?? '',
                                                );
                                              }),
                                              const SizedBox(height: 60),
                                            ],
                                          );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
        navigateToViewAllMedication: navigateToViewAllMedication,
      ),
    );
  }
}
