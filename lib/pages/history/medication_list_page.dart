import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Import the intl package
import 'package:shared_preferences/shared_preferences.dart'; // For token storage

class MedicationListPage extends StatefulWidget {
  final int elderlyId;
  final DateTime selectedDate;


  MedicationListPage({required this.elderlyId, required this.selectedDate});

  @override
  _MedicationListPageState createState() => _MedicationListPageState();
}

class _MedicationListPageState extends State<MedicationListPage> {
  List<dynamic> allMedications = []; // Define allMedications as a class-level variable
  List<dynamic> filteredMedications = []; // Store filtered medications for the selected date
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
      final token = prefs.getString('auth_token'); // Replace 'auth_token' with your key

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      // Format the selected date as YYYY-MM-DD
      final selectedDateString = widget.selectedDate.toIso8601String().split("T")[0];

      // Fetch medication history for the selected date
      final response = await http.get(
        Uri.parse(
          'http://54.254.89.173:80/api/medication_history/${widget.elderlyId}?start_date=$selectedDateString&end_date=$selectedDateString',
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
            allMedications = flattenGroupedHistory(data['history']); // Flatten the grouped history
            filterMedicationsByDate(); // Filter medications for the selected date
          });
        } else {
          setState(() {
            allMedications = [];
            filteredMedications = [];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No medication history found')),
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
      setState(() {
        isLoading = false;
      });
    }
  }

// Function to flatten the grouped history into a list of medication records
  List<dynamic> flattenGroupedHistory(Map<String, dynamic> groupedHistory) {
    List<dynamic> flattened = [];
    groupedHistory.forEach((date, records) {
      flattened.addAll(records);
    });
    return flattened;
  }

// Function to filter medications by the selected date
  void filterMedicationsByDate() {
    final selectedDateString = DateFormat('yyyy-MM-dd').format(widget.selectedDate);

    setState(() {
      filteredMedications = allMedications.where((medication) {
        final timestamp = medication['timestamp'];
        if (timestamp == null) return false;

        try {
          // Parse the timestamp into a DateTime object
          final medicationDate = DateTime.parse(timestamp).toLocal();

          // Compare only the date part
          final medicationDateString = DateFormat('yyyy-MM-dd').format(medicationDate);
          return medicationDateString == selectedDateString;
        } catch (e) {
          print("Error parsing timestamp: $e");
          return false;
        }
      }).toList();
    });

    print('Filtered Medications: $filteredMedications');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Medications on ${widget.selectedDate.toLocal().toString().split(" ")[0]}'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : filteredMedications.isEmpty
          ? Center(child: Text('No medications found for this date'))
          : ListView.builder(
        itemCount: filteredMedications.length,
        itemBuilder: (context, index) {
          final medication = filteredMedications[index];
          return Card(
            elevation: 4,
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medication['medication_name'] ?? 'Unknown Medication',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('Dosage: ${medication['dosage'] ?? 'N/A'}'),
                  Text('Status: ${medication['status'] ?? 'N/A'}'),
                  Text('Note: ${medication['note'] ?? 'N/A'}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}