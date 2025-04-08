import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../widgets/custom_cards.dart';

class PastHomePage extends StatefulWidget {
  final int elderlyId;

  const PastHomePage({super.key, required this.elderlyId});

  @override
  State<PastHomePage> createState() => _PastHomePageState();
}

class _PastHomePageState extends State<PastHomePage> {
  List<dynamic> missedMedications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMissedMedications();
  }

  Future<void> fetchMissedMedications() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) throw Exception('Token not found.');

      final response = await http.get(
        Uri.parse(
            'http://54.254.89.173:80/api/medication/missed_schedules/${widget.elderlyId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => missedMedications = data['missed_schedules'] ?? []);
      } else {
        throw Exception('Failed to fetch missed medications');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Container(
            height: 400,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: 2.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: missedMedications.isEmpty
                ? const Center(child: Text('No missed medications.'))
                : ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: missedMedications.length,
                    itemBuilder: (context, index) {
                      final med = missedMedications[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom:
                              index == missedMedications.length - 1 ? 0 : 12,
                        ),
                        child: MissedMedicationCard(
                          name: med['medication_name'] ?? 'Unknown',
                          dosage: med['dosage'] ?? 'N/A',
                          time: med['scheduled_time'] ?? 'N/A',
                          tagText: med['mealTiming'] ?? 'No instruction',
                          mode: med['mode_of_intake'] ?? '',
                          historyId: med['history_id'],
                        ),
                      );
                    },
                  ),
          );
  }
}
