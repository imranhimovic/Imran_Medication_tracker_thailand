import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/cards/custom_cards.dart';
import '../../widgets/buttons/custom_buttons.dart';

class MissedActivityPage extends StatefulWidget {
  final int elderlyId;

  const MissedActivityPage({super.key, required this.elderlyId});

  @override
  State<MissedActivityPage> createState() => _MissedActivityPageState();
}

class _MissedActivityPageState extends State<MissedActivityPage> {
  List<dynamic> missedActivities = [];
  bool isLoading = true;
  Set<int> performedHistoryIds = {};

  @override
  void initState() {
    super.initState();
    fetchMissedActivities();
  }

  Future<void> fetchMissedActivities() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) throw Exception('Token not found.');

      final response = await http.get(
        Uri.parse(
            'http://54.254.89.173/api/activity/missed_schedules/${widget.elderlyId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => missedActivities = data['missed_schedules'] ?? []);
      } else {
        throw Exception('Failed to fetch missed activities');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> markAsPerformed(Map<String, dynamic> act) async {
    final dynamic rawHistoryId = act['history_id'];
    if (rawHistoryId == null || rawHistoryId is! int) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid history ID')),
      );
      return;
    }

    final int historyId = rawHistoryId;
    final String activityType = act['activity_type'] ?? '';

    String url = '';
    Map<String, dynamic> body = {"status": "Performed", "note": ""};

    if (activityType.toLowerCase().contains('pressure')) {
      url =
          'http://54.254.89.173/api/activity_history/blood_pressure/$historyId';
      body.addAll({
        "systolic": null,
        "diastolic": null,
        "pulse": null,
      });
    } else if (activityType.toLowerCase().contains('sugar')) {
      url = 'http://54.254.89.173/api/activity_history/blood_sugar/$historyId';
      body.addAll({
        "sugar_level": null,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unsupported activity type')),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) throw Exception('Token not found');

      final response = await http.put(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        setState(() => performedHistoryIds.add(historyId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marked as Performed')),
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
                  'Missed Activities',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : missedActivities.isEmpty
                          ? const Center(
                              child: Text(
                                'No missed activities.',
                                style: TextStyle(color: Colors.black),
                              ),
                            )
                          : ListView.separated(
                              itemCount: missedActivities.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 1),
                              itemBuilder: (context, index) {
                                final act = missedActivities[index];

                                // Extract correct history ID
                                final historyId = act['bp_history_id'] ??
                                    act['bs_history_id'];

                                if (historyId == null || historyId is! int) {
                                  print(
                                      '⚠️ Missing valid history ID for entry at index $index: $act');
                                  return const SizedBox();
                                }

                                // Parse combined date and time
                                DateTime? dt;
                                try {
                                  final start =
                                      act['start_date']; // e.g., "2025-04-08"
                                  final time =
                                      act['scheduled_time']; // e.g., "17:36:00"
                                  dt = DateTime.parse('$start $time');
                                } catch (e) {
                                  print(
                                      '⚠️ Error parsing datetime for $act → $e');
                                }

                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index == missedActivities.length - 1
                                        ? 0
                                        : 0.1,
                                  ),
                                  child: Column(
                                    children: [
                                      MissedActivityCard(
                                        activityType:
                                            act['activity_type'] ?? 'Unknown',
                                        time: act['scheduled_time'] ?? 'N/A',
                                        date: act['start_date'] ?? '',
                                        historyId: historyId,
                                        onPerformed:
                                            null, // Read-only in past_activity
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                  ),
                                );
                              }),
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
