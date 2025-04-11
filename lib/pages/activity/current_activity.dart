import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../widgets/cards/custom_cards.dart';
import '../../widgets/buttons/custom_buttons.dart';

class CurrentActivityPage extends StatefulWidget {
  final int elderlyId;

  const CurrentActivityPage({super.key, required this.elderlyId});

  @override
  State<CurrentActivityPage> createState() => _CurrentActivityPageState();
}

class _CurrentActivityPageState extends State<CurrentActivityPage> {
  List<dynamic> activities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchActivities();
  }

  Future<void> fetchActivities() async {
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

      final response = await http.get(
        Uri.parse(
            'http://54.254.89.173/api/activity/reminders/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[DEBUG] Sample activity: ${data.isNotEmpty ? data[0] : "none"}');
        setState(() => activities = data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch activities')),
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
    final today = DateTime.now();
    final weekday = DateFormat('EEEE').format(today); // e.g., "Wednesday"

    final todayActivities = activities
        .where((act) =>
            (act['scheduled_day']?.toString().toLowerCase() ?? '') ==
            weekday.toLowerCase())
        .toList()
      ..sort((a, b) {
        final t1 = a['scheduled_time'] as String? ?? '';
        final t2 = b['scheduled_time'] as String? ?? '';
        return t1.compareTo(t2);
      });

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
                  'Activities for Today',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : todayActivities.isEmpty
                          ? const Center(
                              child: Text('No activities scheduled for today'),
                            )
                          : ListView.builder(
                              itemCount: todayActivities.length,
                              itemBuilder: (context, index) {
                                final act = todayActivities[index];
                                final rawStart = act['start_date'] ?? '';
                                final rawTime = act['scheduled_time'] ?? '';

                                DateTime? dt;
                                String formattedTime = 'Invalid Time';

                                try {
                                  final parsedDate = DateFormat(
                                          "EEE, dd MMM yyyy HH:mm:ss 'GMT'")
                                      .parse(rawStart, true)
                                      .toLocal();

                                  final timeParts = rawTime
                                      .split(':')
                                      .map(int.parse)
                                      .toList();

                                  dt = DateTime(
                                    parsedDate.year,
                                    parsedDate.month,
                                    parsedDate.day,
                                    timeParts[0],
                                    timeParts[1],
                                    timeParts[2],
                                  );

                                  // Format like "7:38 PM"
                                  formattedTime = DateFormat.jm().format(dt);
                                } catch (_) {
                                  return const SizedBox
                                      .shrink(); // skip if invalid
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: CustomActivityCard(
                                    activityType:
                                        act['activity_type'] ?? 'Unknown',
                                    scheduledDateTime: dt,
                                  ),
                                );
                              },
                            ),
                ),
              ),
              const SizedBox(height: 8),
              ModalCloseButton(onPressed: () => Navigator.pop(context, true)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
