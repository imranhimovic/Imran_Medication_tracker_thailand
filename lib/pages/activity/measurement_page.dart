import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/cards/custom_measurement_card.dart';


class MeasurementPage extends StatefulWidget {
  final int elderlyId;

  const MeasurementPage({super.key, required this.elderlyId});

  @override
  _MeasurementPageState createState() => _MeasurementPageState();
}

class _MeasurementPageState extends State<MeasurementPage> {
  Map<String, dynamic>? mostRecentBP;
  Map<String, dynamic>? mostRecentSugar;
  Map<String, dynamic>? nextBPReminder;
  Map<String, dynamic>? nextSugarReminder;

  bool isLoading = true;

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

      // Fetch data for Blood Pressure and Blood Sugar
      await fetchBloodPressureData(token);
      await fetchBloodSugarData(token);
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

  Future<void> fetchBloodPressureData(String token) async {
    try {
      final bpResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_pressure_history/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (bpResponse.statusCode == 200) {
        final bpData = jsonDecode(bpResponse.body);
        setState(() {
          mostRecentBP = getMostRecentRecord(bpData?['history']);
        });
      }

      final nextBPResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_pressure/reminders/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (nextBPResponse.statusCode == 200) {
        final nextBPData = jsonDecode(nextBPResponse.body);
        for (final bp in nextBPData) {
          ScheduleManager.scheduleMedication(
              bp['schedule_id'].toString(),
              bp['activity_type'],
              bp['scheduled_time'],
              bp['scheduled_day'],
              endDate: bp['end_date']);
        }

        setState(() {
          nextBPReminder = getNextImmediateReminder(nextBPData);
        });
      }
    } catch (e) {
      print('Error fetching Blood Pressure data: $e');
    }
  }

  Future<void> fetchBloodSugarData(String token) async {
    try {
      final sugarResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_sugar_history/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (sugarResponse.statusCode == 200) {
        final sugarData = jsonDecode(sugarResponse.body);
        setState(() {
          mostRecentSugar = getMostRecentRecord(sugarData?['history']);
        });
      }

      final nextSugarResponse = await http.get(
        Uri.parse('http://54.254.89.173:80/api/blood_sugar/reminders/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (nextSugarResponse.statusCode == 200) {
        final nextSugarData = jsonDecode(nextSugarResponse.body);
        for (final bp in nextSugarData) {
          ScheduleManager.scheduleMedication(
              bp['schedule_id'].toString(),
              bp['activity_type'],
              bp['scheduled_time'],
              bp['scheduled_day'],
              endDate:bp['end_date']);
        }
        setState(() {
          nextSugarReminder = getNextImmediateReminder(nextSugarData);
        });
      }
    } catch (e) {
      print('Error fetching Blood Sugar data: $e');
    }
  }

  Map<String, dynamic>? getMostRecentRecord(Map<String, dynamic>? history) {
    if (history == null || history.isEmpty) return null;
    final sortedDates = history.keys.toList()..sort();
    final lastDateKey = sortedDates.last;
    final lastDateRecords = history[lastDateKey];
    return lastDateRecords.isNotEmpty ? lastDateRecords.last : null;
  }

  Map<String, dynamic>? getNextImmediateReminder(List<dynamic>? reminders) {
    if (reminders == null || reminders.isEmpty) return null;
    return reminders.first; // Assuming reminders are sorted
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [

              const Text(
                'Measurement Page',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 8),
              CustomMeasurementCard(
                title: 'Blood Pressure',
                history: mostRecentBP,
                nextReminder: nextBPReminder,
                elderlyId: widget.elderlyId,
              ),
              CustomMeasurementCard(
                title: 'Blood Sugar',
                history: mostRecentSugar,
                nextReminder: nextSugarReminder,
                elderlyId: widget.elderlyId,
              ),
            ],
          ),
        ),
      ),
    );
  }}