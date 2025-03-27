import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class MeasurementPage extends StatefulWidget {
  final int elderlyId;

  MeasurementPage({required this.elderlyId});

  @override
  _MeasurementPageState createState() => _MeasurementPageState();
}

class _MeasurementPageState extends State<MeasurementPage> {
  Map<String, dynamic>? mostRecentBP;
  Map<String, dynamic>? mostRecentSugar;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // Fetch BP and Sugar Data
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

      // Fetch BP History
      final bpResponse = await http.get(
        Uri.parse(
            'http://54.254.89.173:80/api/blood_pressure_history/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Fetch Sugar History
      final sugarResponse = await http.get(
        Uri.parse(
            'http://54.254.89.173:80/api/blood_sugar_history/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (bpResponse.statusCode == 200 && sugarResponse.statusCode == 200) {
        final bpData = jsonDecode(bpResponse.body);
        final sugarData = jsonDecode(sugarResponse.body);

        setState(() {
          mostRecentBP = getMostRecentRecord(bpData['history']);
          mostRecentSugar = getMostRecentRecord(sugarData['history']);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch data')),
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

  // Get the most recent record from the history
  Map<String, dynamic>? getMostRecentRecord(Map<String, dynamic> history) {
    Map<String, dynamic>? mostRecent;
    DateTime? mostRecentTimestamp;

    history.forEach((date, records) {
      for (var record in records) {
        final timestamp = DateTime.parse(record['timestamp']);
        if (mostRecentTimestamp == null ||
            timestamp.isAfter(mostRecentTimestamp!)) {
          mostRecentTimestamp = timestamp;
          mostRecent = record;
        }
      }
    });

    return mostRecent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Measurements'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Most Recent Blood Pressure
                  if (mostRecentBP != null)
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Most Recent Blood Pressure',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Text('Systolic: ${mostRecentBP!['systolic']}'),
                            Text('Diastolic: ${mostRecentBP!['diastolic']}'),
                            Text('Pulse: ${mostRecentBP!['pulse']}'),
                            Text('Status: ${mostRecentBP!['status']}'),
                            Text('Timestamp: ${mostRecentBP!['timestamp']}'),
                          ],
                        ),
                      ),
                    ),

                  // Most Recent Blood Sugar
                  if (mostRecentSugar != null)
                    Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Most Recent Blood Sugar',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Text(
                                'Sugar Level: ${mostRecentSugar!['sugar_level']}'),
                            Text('Status: ${mostRecentSugar!['status']}'),
                            Text('Timestamp: ${mostRecentSugar!['timestamp']}'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
