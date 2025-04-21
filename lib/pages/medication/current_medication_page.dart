import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/notifications/notification_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/cards/custom_cards.dart';
import '../../widgets/buttons/custom_buttons.dart';
import '../../notifications/schedule_manager.dart';
import '../../widgets/cards/home_page_medication_card.dart';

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
    print(
        'CurrentMedicationPage initialized with elderlyId: ${widget.elderlyId}');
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

        NotificationStore.printSchedules();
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
        .where((med) => med['scheduled_day'] == todayWeekday)
        .toList();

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
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : todayMedications.isEmpty
                          ? const Center(
                              child: Text('No medications scheduled for today'),
                            )
                          : ListView.builder(
                              itemCount: todayMedications.length,
                              itemBuilder: (context, index) {
                                final med = todayMedications[index];
                                return CustomMedicationCard(
                                  name: med['medication_name'] ?? 'Unknown',
                                  quantity: med['quantity'] ?? 'N/A',
                                  modeOfIntake: med['mode_of_intake'] ?? 'N/A',
                                  time: med['scheduled_time'] ?? 'N/A',
                                  tagText: med['mealTiming'] ?? 'Before eat',
                                  imageUrl: med['image_url'] ?? '',
                                  dosage: med['dosage'] ?? " ",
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
      final dayStr = med['scheduled_day'] ?? 'Monday';
      final endDate = med['end_date']; // Optional, can be null

      final parts = timeStr.split(':'); // HH:mm:ss
      final now = DateTime.now();
      DateTime scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );

      final targetWeekday = ScheduleManager.getWeekdayNumber(dayStr); // 1-7

      if (scheduledTime.weekday != targetWeekday ||
          scheduledTime.isBefore(now)) {
        // Move to the next occurrence of targetWeekday
        int daysUntilTarget = (targetWeekday - scheduledTime.weekday) % 7;
        if (daysUntilTarget == 0) {
          daysUntilTarget = 7; // today has already passed, so jump to next week
        }
        scheduledTime = scheduledTime.add(Duration(days: daysUntilTarget));
      }

      ScheduleManager.scheduleMedication(
        scheduleId,
        name,
        timeStr,
        dayStr,
        endDate: endDate,
        dosage: med['dosage'],
      );
    }

    NotificationStore.printSchedules();
  }
}
