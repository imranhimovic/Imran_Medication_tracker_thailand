import 'package:flutter/material.dart';
import 'dart:ui'; // for BackdropFilter
import 'package:intl/intl.dart'; // for date formatting
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import '../widgets/custom_cards.dart';
import 'notification_data_service.dart';
import 'notification_store.dart'; // Import the DataFetcher class

class CombinedDataPopup extends StatefulWidget {
  final int elderlyId;

  const CombinedDataPopup({super.key, required this.elderlyId});

  @override
  State<CombinedDataPopup> createState() => _CombinedDataPopupState();
}

class _CombinedDataPopupState extends State<CombinedDataPopup> {
  bool isLoading = true;
  List<dynamic> medications = [];
  Map<String, dynamic>? nextBPReminder;
  Map<String, dynamic>? nextSugarReminder;

  final TextEditingController sysController = TextEditingController();
  final TextEditingController diaController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  final TextEditingController sugarLevelController = TextEditingController();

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
      final dataFetcher = DataFetcher();

      // Fetch medication data
      medications = await dataFetcher.fetchMedications(widget.elderlyId);
      for (final med in medications) {
        ScheduleManager.scheduleMedication(
            med['schedule_id'].toString(),
            med['medication_name'],
            med['scheduled_time'],
            med['scheduled_day'],
            med['end_date']);
      }

      NotificationStore.printSchedules();
      // Fetch measurement data (Blood Pressure and Blood Sugar)
      nextBPReminder = await dataFetcher.fetchBloodPressureData(widget.elderlyId);
      nextSugarReminder = await dataFetcher.fetchBloodSugarData(widget.elderlyId);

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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // Transparent background for the dialog
      child: Stack(
        children: [
          // Popup content
          Align(
            alignment: Alignment.center,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView( // Wrap the entire content in SingleChildScrollView
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '${DateTime.now().weekday == DateTime.monday ? 'Monday' :
                              DateTime.now().weekday == DateTime.tuesday ? 'Tuesday' :
                              DateTime.now().weekday == DateTime.wednesday ? 'Wednesday' :
                              DateTime.now().weekday == DateTime.thursday ? 'Thursday' :
                              DateTime.now().weekday == DateTime.friday ? 'Friday' :
                              DateTime.now().weekday == DateTime.saturday ? 'Saturday' : 'Sunday'}, '
                                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${TimeOfDay.now().format(context)} Lists',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                        children: [
                          // Medication section
                          const Text('Medications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
                          ...medications.isNotEmpty
                              ? medications.map((med) {
                            return CustomMedicationCard(
                              name: med['name'] ?? 'Unknown',
                              dosage: med['dosage'] ?? 'N/A',
                              time: med['scheduled_time'] ?? 'N/A',
                              tagText: med['mealTiming'] ?? 'Before eat',
                              imageUrl: med['image_url'] ?? '',
                            );
                          }).toList()
                              : [Text('No medications to show.')],

                          // Blood Pressure section
                          const SizedBox(height: 20),
                          const Text('Blood Pressure', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextBPReminder != null
                              ? Column(
                            children: [
                              Text('Next Reminder: ${nextBPReminder!['time']}'),
                              const SizedBox(height: 10),
                              Text('Enter Blood Pressure Data:'),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: sysController,
                                      decoration: const InputDecoration(labelText: 'Systolic (Sys)'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: diaController,
                                      decoration: const InputDecoration(labelText: 'Diastolic (Dia)'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: pulseController,
                                decoration: const InputDecoration(labelText: 'Pulse'),
                              ),
                            ],
                          )
                              : Text('No blood pressure reminder available.'),

                          // Blood Sugar section
                          const SizedBox(height: 20),
                          const Text('Blood Sugar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextSugarReminder != null
                              ? Column(
                            children: [
                              Text('Next Reminder: ${nextSugarReminder!['time']}'),
                              const SizedBox(height: 10),
                              Text('Enter Blood Sugar Level:'),
                              TextField(
                                controller: sugarLevelController,
                                decoration: const InputDecoration(labelText: 'Sugar Level'),
                              ),
                            ],
                          )
                              : Text('No blood sugar reminder available.'),
                        ],
                      ),
                      // Centered 'Done' button
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Close the popup
                          },
                          child: const Text('Done'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
