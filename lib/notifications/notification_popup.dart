import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';

import 'notification_data_service.dart';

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

  final DataService _dataService = DataService();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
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

      final fetchedMeds = await _dataService.getMedications(widget.elderlyId, token);
      final fetchedBP = await _dataService.getBloodPressureReminders(widget.elderlyId, token);
      final fetchedSugar = await _dataService.getBloodSugarReminders(widget.elderlyId, token);

      final now = DateTime.now();

      setState(() {
        medications = fetchedMeds.where((med) {
          final time = DateTime.parse(med['time']);
          return now.difference(time).abs() <= Duration(minutes: 2);
        }).toList();

        nextBPReminder = fetchedBP.cast<Map<String, dynamic>?>().firstWhere(
              (bp) {
            final time = DateTime.parse(bp!['time']);
            return now.difference(time).abs() <= Duration(minutes: 2);
          },
          orElse: () => null,
        );

        nextSugarReminder = fetchedSugar.cast<Map<String, dynamic>?>().firstWhere(
              (sugar) {
            final time = DateTime.parse(sugar!['time']);
            return now.difference(time).abs() <= Duration(minutes: 2);
          },
          orElse: () => null,
        );
      });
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
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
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
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('Medications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ...medications.isNotEmpty
                              ? medications.map((med) => ListTile(
                            title: Text(med['name'] ?? 'Unknown'),
                            subtitle: Text(med['dosage'] ?? 'N/A'),
                          ))
                              : [const Text('No medications to show.')],

                          const SizedBox(height: 20),
                          const Text('Blood Pressure', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextBPReminder != null
                              ? Text('Next Reminder: ${nextBPReminder!['time']}')
                              : const Text('No blood pressure reminder matching the time.'),

                          const SizedBox(height: 20),
                          const Text('Blood Sugar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextSugarReminder != null
                              ? Text('Next Reminder: ${nextSugarReminder!['time']}')
                              : const Text('No blood sugar reminder matching the time.'),
                        ],
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
