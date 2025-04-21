import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/cards/daily_log_medicine_card.dart';

class MedicationListPage extends StatefulWidget {
  final int elderlyId;
  final DateTime selectedDate;

  const MedicationListPage({super.key, required this.elderlyId, required this.selectedDate});

  @override
  _MedicationListPageState createState() => _MedicationListPageState();
}

class _MedicationListPageState extends State<MedicationListPage> {
  List<dynamic> medicationHistory = [];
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

      // Format the selected date and end date as 'YYYY-MM-DD'
      final selectedDateString = DateFormat('yyyy-MM-dd').format(widget.selectedDate);
      final endDate = widget.selectedDate.add(const Duration(days: 1)); // Tomorrow
      final endDateString = DateFormat('yyyy-MM-dd').format(endDate);

      print('Selected Date: $selectedDateString'); // Debugging
      print('End Date: $endDateString'); // Debugging

      final response = await http.get(
        Uri.parse(
          'http://54.254.89.173:80/api/medication_history/${widget.elderlyId}?start_date=$selectedDateString&end_date=$endDateString',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['history'] != null) {
          setState(() {
            // Safely handle null values for the selected date
            medicationHistory = data['history'][selectedDateString] ?? [];
          });
        } else {
          setState(() => medicationHistory = []);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No medication history found')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch medication history: ${response.body}')),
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
    final String formattedDate = DateFormat('EEE, dd MMM yyyy').format(widget.selectedDate);
    print(widget.selectedDate); // Debugging

    return Scaffold(
      backgroundColor: const Color(0xFFFF8040),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Medication List
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : medicationHistory.isEmpty
                      ? const Center(
                    child: Text(
                      'No medications found for this date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  )
                      : ListView.builder(
                    itemCount: medicationHistory.length,
                    itemBuilder: (context, index) {
                      final medication = medicationHistory[index];
                      final medicationName = medication['medication_name'] ?? 'Unknown Medication';
                      final status = medication['status'] ?? 'Unknown Status';
                      final timestamp = medication['timestamp'] ?? 'Unknown Time';
                      final dosage = medication['dosage'] ?? 'Unknown dosage';
                      final modeOfIntake = medication['mode_of_intake'] ?? 'Unknown Intake';

                      String formattedTime = 'Unknown Time';
                      try {
                        final dateTime = DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'")
                            .parseUTC(timestamp)
                            .toLocal();
                        formattedTime = DateFormat('HH:mm').format(dateTime);
                      } catch (e) {
                        print("Error parsing timestamp: $e");
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                        child: StyledMedicationCard(
                          name: medicationName,
                          dosage: dosage,
                          time: formattedTime,
                          modeOfIntake: modeOfIntake,
                          status: status,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}