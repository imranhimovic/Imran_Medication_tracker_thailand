import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/cards/custom_cards.dart'; // For MissedActivityCard
import 'missed_activity.dart';
import '../../widgets/buttons/custom_buttons.dart';

class PastActivityPage extends StatefulWidget {
  final int elderlyId;

  const PastActivityPage({super.key, required this.elderlyId});

  @override
  State<PastActivityPage> createState() => _PastActivityPageState();
}

class _PastActivityPageState extends State<PastActivityPage> {
  List<dynamic> missedActivities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMissedActivities(); // make sure this line works
  }

  Future<void> fetchMissedActivities() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authorization token not found.');
      }

      final response = await http.get(
        Uri.parse(
          'http://54.254.89.173/api/activity/missed_schedules/${widget.elderlyId}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          missedActivities = (data['missed_schedules'] ?? []).take(3).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to fetch missed activities');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : SizedBox.expand(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🆕 Reload button above the border box
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Reload missed activities',
                    onPressed: () => fetchMissedActivities(),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: missedActivities.isEmpty
                              ? const Center(
                                  child: Text('No missed activities.'))
                              : ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: missedActivities.length,
                                  itemBuilder: (context, index) {
                                    final act = missedActivities[index];
                                    final historyId = act['bp_history_id'] ??
                                        act['bs_history_id'];

                                    if (historyId == null ||
                                        historyId is! int) {
                                      print(
                                          '⚠️ Missing valid history ID for entry at index $index: $act');
                                      return const SizedBox();
                                    }

                                    DateTime? dt;
                                    try {
                                      final start = act['start_date'];
                                      final time = act['scheduled_time'];
                                      dt = DateTime.parse('$start $time');
                                    } catch (e) {
                                      print(
                                          '⚠️ Error parsing datetime for $act → $e');
                                    }

                                    return Padding(
                                      padding: EdgeInsets.only(
                                          bottom: index ==
                                                  missedActivities.length - 1
                                              ? 0
                                              : 0.1),
                                      child: Column(
                                        children: [
                                          MissedActivityCard(
                                            activityType:
                                                act['activity_type'] ??
                                                    'Unknown',
                                            time:
                                                act['scheduled_time'] ?? 'N/A',
                                            date: act['start_date'] ?? '',
                                            historyId: historyId,
                                            onPerformed: null,
                                          ),
                                          const SizedBox(height: 6),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 8),
                        CustomPrimaryButton(
                          text: 'View More',
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => Padding(
                                padding: EdgeInsets.only(
                                  top: MediaQuery.of(context).padding.top + 20,
                                ),
                                // child: MissedActivityPage(
                                //   elderlyId: widget.elderlyId),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
  }
}
