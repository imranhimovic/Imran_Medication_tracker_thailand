import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/cards/custom_cards.dart';
import '../../widgets/buttons/custom_buttons.dart';
import '../../widgets/cards/custom_cards.dart';

class MissedMedicationPage extends StatefulWidget {
  final int elderlyId;

  const MissedMedicationPage({super.key, required this.elderlyId});

  @override
  State<MissedMedicationPage> createState() => _MissedMedicationPageState();
}

class _MissedMedicationPageState extends State<MissedMedicationPage> {
  List<dynamic> missedMedications = [];
  bool isLoading = true;
  Set<int> takenHistoryIds = {};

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

  Future<void> markAsTaken(int historyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) throw Exception('Token not found');

      final response = await http.put(
        Uri.parse('http://54.254.89.173:80/api/medication_history/$historyId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"status": "Taken", "note": ""}),
      );

      if (response.statusCode == 200) {
        setState(() => takenHistoryIds.add(historyId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marked as Taken')),
        );
      } else {
        throw Exception('Failed to update status');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'Missed Medications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black, // Ensures no red text
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : missedMedications.isEmpty
                          ? const Center(
                              child: Text(
                                'No missed medications.',
                                style: TextStyle(color: Colors.black),
                              ),
                            )
                          : ListView.separated(
                              itemCount: missedMedications.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final med = missedMedications[index];
                                final historyId = med['history_id'];
                                return MissedMedicationForTodayCard(
                                  name: med['medication_name'] ?? 'Unknown',
                                  dosage: med['dosage'] ?? 'N/A',
                                  time: med['scheduled_time'] ?? 'N/A',
                                  tagText:
                                      med['mealTiming'] ?? 'No instruction',
                                  mode: med['mode_of_intake'] ?? '',
                                  historyId: historyId,
                                  onTaken: takenHistoryIds.contains(historyId)
                                      ? null
                                      : () => markAsTaken(historyId),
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
}
