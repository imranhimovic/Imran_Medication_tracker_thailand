import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/custom_cards.dart';
import '../../widgets/custom_buttons.dart';
import '../../notifications/schedule_manager.dart';

class CurrentMedicationPage extends StatefulWidget {
  final int elderlyId;

  const CurrentMedicationPage({super.key, required this.elderlyId});

  @override
  State<CurrentMedicationPage> createState() => _CurrentMedicationPageState();
}

class _CurrentMedicationPageState extends State<CurrentMedicationPage> {
  List<dynamic> medications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    print('CurrentMedicationPage initialized with elderlyId: ${widget.elderlyId}');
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
        print('Fetched medications status: ${response.statusCode}');
        scheduleSyncedMedications(data);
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 12),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Medication for Today',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : medications.isEmpty
                          ? const Center(child: Text('No medications found'))
                          : ListView.builder(
                              itemCount: medications.length,
                              itemBuilder: (context, index) {
                                final med = medications[index];
                                return CustomMedicationCard(
                                  name: med['medication_name'] ?? 'Unknown',
                                  dosage: med['dosage'] ?? 'N/A',
                                  time: med['scheduled_time'] ?? 'N/A',
                                  tagText:
                                      med['mealTiming'] ?? 'Before flutteat',
                                  imageUrl: med['image_url'] ?? '',
                                );
                              },
                            ),
                ),
              ),
              const SizedBox(height: 8),
              ModalCloseButton(onPressed: () => Navigator.pop(context)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void scheduleSyncedMedications(List<dynamic> meds) {
    print("Scheduling medications $meds");
    for (final med in meds) {
      final scheduleId = med['schedule_id'].toString();
      final name = med['medication_name'];
      final timeStr = med['scheduled_time'] ?? '00:00:00';

      final parts = timeStr.split(':'); // HH:mm:ss
      final now = DateTime.now();
      DateTime scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );


      final targetWeekday = _getWeekdayNumber(med['scheduled_day']); // e.g., "Saturday" → 6


      while (scheduledTime.weekday != targetWeekday || scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
        // print("Rescheduling to next $targetWeekday: ${scheduledTime.weekday}");
      }
      

      ScheduleManager.scheduleMedication(
        scheduleId: scheduleId,
        time: scheduledTime,
        medName: name,
      );
    
    }
  }
  int _getWeekdayNumber(String weekday) {
    switch (weekday.toLowerCase()) {
      case 'monday':
        return DateTime.monday;
      case 'tuesday':
        return DateTime.tuesday;
      case 'wednesday':
        return DateTime.wednesday;
      case 'thursday':
        return DateTime.thursday;
      case 'friday':
        return DateTime.friday;
      case 'saturday':
        return DateTime.saturday;
      case 'sunday':
        return DateTime.sunday;
      default:
        throw Exception('Invalid weekday: $weekday');
    }
  }
}
