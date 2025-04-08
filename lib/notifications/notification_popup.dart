import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_data_service.dart'; // Import the DataService class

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
  final DataService dataService = DataService(); // Create an instance of the DataService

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

      // Fetch medication data
      final medicationData = await dataService.fetchMedications(widget.elderlyId, token);
      // Fetch measurement data (Blood Pressure and Blood Sugar)
      final bpData = await dataService.fetchBloodPressureData(widget.elderlyId, token);
      final sugarData = await dataService.fetchBloodSugarData(widget.elderlyId, token);

      setState(() {
        medications = medicationData;
        nextBPReminder = bpData;
        nextSugarReminder = sugarData;
      });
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
          // Blur effect for the background
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
              child: Container(
                color: Colors.black.withOpacity(0), // Transparent color for blur effect
              ),
            ),
          ),
          // Popup content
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
                    const Text(
                      'Scheduled Medication and Measurements',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // Medication section
                          const Text('Medications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ...medications.isNotEmpty
                              ? medications.map((med) {
                            return ListTile(
                              title: Text(med['name'] ?? 'Unknown'),
                              subtitle: Text(med['dosage'] ?? 'N/A'),
                            );
                          }).toList()
                              : [Text('No medications to show.')],

                          // Blood Pressure section
                          const SizedBox(height: 20),
                          const Text('Blood Pressure', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextBPReminder != null
                              ? Text('Next Reminder: ${nextBPReminder!['time']}')
                              : Text('No blood pressure reminder matching the time.'),

                          // Blood Sugar section
                          const SizedBox(height: 20),
                          const Text('Blood Sugar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          nextSugarReminder != null
                              ? Text('Next Reminder: ${nextSugarReminder!['time']}')
                              : Text('No blood sugar reminder matching the time.'),
                        ],
                      ),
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
        ],
      ),
    );
  }
}
