import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

import '../../widgets/live_time_text.dart';
import '../../widgets/buttons/custom_buttons.dart';
import '../../widgets/cards/custom_cards.dart';

import 'current_activity.dart';
import 'past_activity.dart';

class MainActivityPage extends StatefulWidget {
  final int elderlyId;

  const MainActivityPage({super.key, required this.elderlyId});

  @override
  State<MainActivityPage> createState() => _MainActivityPageState();
}

class _MainActivityPageState extends State<MainActivityPage> {
  List<dynamic> activities = [];
  bool isLoading = true;
  bool showPastView = false;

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
        setState(() => isLoading = false);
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
        print('✅ Activity reminders response: $data');
        setState(() => activities = data); // flat list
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

  Widget _buildToggleButton(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.blue,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isActive ? Colors.grey[800] : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayActivities() {
    final today = DateTime.now();
    final todayWeekday = DateFormat('EEEE').format(today);

    final todayActivities = activities
        .where((act) =>
            act['scheduled_day'] == todayWeekday &&
            act['scheduled_time'] != null &&
            act['start_date'] != null)
        .toList();

    todayActivities.sort((a, b) {
      final t1 = a['scheduled_time'] as String;
      final t2 = b['scheduled_time'] as String;
      return t1.compareTo(t2);
    });

    final topThree = todayActivities.take(3).toList();

    print('🧪 Filtered $todayWeekday activities: $topThree');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Expanded(
            child: topThree.isEmpty
                ? const Center(child: Text('No activities scheduled for today'))
                : ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: topThree.length,
                    itemBuilder: (context, index) {
                      final act = topThree[index];
                      DateTime? dt;

                      try {
                        final rawStart = act['start_date'];
                        final rawTime = act['scheduled_time'];

                        // Parse start_date (e.g., Tue, 08 Apr 2025 00:00:00 GMT)
                        final parsedStartDate =
                            DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'")
                                .parse(rawStart, true)
                                .toLocal();

                        // Parse time and override the time of the parsedStartDate
                        final timeParts =
                            rawTime.split(':').map(int.parse).toList();

                        dt = DateTime(
                          parsedStartDate.year,
                          parsedStartDate.month,
                          parsedStartDate.day,
                          timeParts[0],
                          timeParts[1],
                          timeParts[2],
                        );
                      } catch (e) {
                        print('⚠️ Error parsing date/time for activity: $e');
                      }

                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: index == topThree.length - 1 ? 0 : 2),
                        child: CustomActivityCard(
                          activityType: act['activity_type'] ?? 'Unknown',
                          scheduledDateTime: dt ?? DateTime.now(),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: CustomPrimaryButton(
              text: 'View More',
              onPressed: () async {
                if (showPastView) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PastActivityPage(elderlyId: widget.elderlyId),
                    ),
                  );
                } else {
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        CurrentActivityPage(elderlyId: widget.elderlyId),
                  );

                  if (result == true) {
                    await Future.delayed(const Duration(milliseconds: 300));
                    fetchActivities();
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateToday = DateFormat('EEE, dd MMM').format(DateTime.now());

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 4),
            Text(
              dateToday,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const LiveTimeText(),
            const SizedBox(height: 0),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 140,
                height: 35,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _buildToggleButton(
                      'Next',
                      !showPastView,
                      () => setState(() => showPastView = false),
                    ),
                    _buildToggleButton(
                      'Missed',
                      showPastView,
                      () => setState(() => showPastView = true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        if (!showPastView)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              icon: const Icon(Icons.refresh),
                              tooltip: 'Reload activities',
                              onPressed: fetchActivities,
                            ),
                          ),
                        Expanded(
                          child: showPastView
                              ? PastActivityPage(elderlyId: widget.elderlyId)
                              : _buildTodayActivities(),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
