import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // For formatting the timestamp
import 'package:medicine_tracker/widgets/custom_cards.dart';
import 'package:shared_preferences/shared_preferences.dart'; // For token storage

class MedicationListPage extends StatefulWidget {
  final int elderlyId;
  final DateTime selectedDate;

  const MedicationListPage(
      {super.key, required this.elderlyId, required this.selectedDate});

  @override
  _MedicationListPageState createState() => _MedicationListPageState();
}

class _MedicationListPageState extends State<MedicationListPage> {
  List<dynamic> medicationHistory = []; // Store the medication history
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMedications();
  }

  Future<void> fetchMedications() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Retrieve the token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final token =
          prefs.getString('auth_token'); // Replace 'auth_token' with your key

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      // Format the selected date as YYYY-MM-DD
      final selectedDateString =
          widget.selectedDate.toIso8601String().split("T")[0];

      // Calculate the end date (one day after the selected date)
      final endDate = widget.selectedDate.add(Duration(days: 1));
      final endDateString = endDate.toIso8601String().split("T")[0];

      // Fetch medication history for the selected date
      final response = await http.get(
        Uri.parse(
          'http://54.254.89.173:80/api/medication_history/${widget.elderlyId}?start_date=$selectedDateString&end_date=$endDateString',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Add the Authorization header
        },
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['history'] != null) {
          setState(() {
            medicationHistory = data['history']
                [selectedDateString]; // Assign the history directly
          });
        } else {
          setState(() {
            medicationHistory = [];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No medication history found')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to fetch medication history: ${response.body}')),
        );
      }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
            'Medications on ${widget.selectedDate.toLocal().toString().split(" ")[0]}'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : medicationHistory.isEmpty
              ? Center(child: Text('No medications found for this date'))
              : ListView.builder(
                  itemCount: medicationHistory.length,
                  itemBuilder: (context, index) {
                    final medication = medicationHistory[index];
                    final medicationName =
                        medication['medication_name'] ?? 'Unknown Medication';
                    final status = medication['status'] ?? 'Unknown Status';
                    final timestamp = medication['timestamp'] ?? 'Unknown Time';
                    final dosage = medication['dosage'] ?? 'Unknown dosage';

                    // Format the timestamp to a readable time
                    String formattedTime = 'Unknown Time';
                    try {
                      final dateTime =
                          DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'")
                              .parseUTC(timestamp)
                              .toLocal();
                      formattedTime = DateFormat('hh:mm a')
                          .format(dateTime); // Format as HH:MM AM/PM
                    } catch (e) {
                      print("Error parsing timestamp: $e");
                    }

                    return  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: SizedBox(
                        width: double.infinity, // Ensure it takes full width
                        child: Padding(
                          padding: const EdgeInsets.all(16.0), // Match padding
                          child: CustomMedicationCard(
                            name: medicationName,
                            dosage: dosage,
                            time: formattedTime,
                            tagText: status == 'Taken' ? 'Taken in time' : (status == 'Missed' ? 'Missed' : 'N/A'),
                            tagStyle: TextStyle(
                              color: Colors.black,
                            ),
                            backgroundColor: status == 'Taken' ? Colors.green[400] : (status == 'Missed' ? Colors.red[400] : Colors.black),

                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
