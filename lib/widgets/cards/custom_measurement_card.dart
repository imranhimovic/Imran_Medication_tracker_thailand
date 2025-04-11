import 'package:flutter/material.dart';
import '../../pages/activity/add_activity_page.dart';

class CustomMeasurementCard extends StatelessWidget {
  final String
      title; // Title of the card (e.g., "Blood Pressure" or "Blood Sugar")
  final Map<String, dynamic>? history; // Most recent history data
  final Map<String, dynamic>? nextReminder; // Next reminder data
  final int elderlyId; // Elderly ID for navigation

  const CustomMeasurementCard({
    super.key,
    required this.title,
    required this.history,
    required this.nextReminder,
    required this.elderlyId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        constraints: const BoxConstraints(
          minHeight: 150, // Minimum height for the card
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Adjust size dynamically
          children: [
            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // History Section
            if (history != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Most Recent:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (title == 'Blood Pressure') ...[
                    Text(
                      'Systolic: ${history!['systolic']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Diastolic: ${history!['diastolic']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Status: ${history!['status']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Timestamp: ${history!['timestamp']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ] else if (title == 'Blood Sugar') ...[
                    Text(
                      'Result: ${history!['sugar_level']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Status: ${history!['status']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      'Timestamp: ${history!['timestamp']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ],
              )
            else
              const Center(
                child: Text(
                  'No History Available',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),

            const Divider(height: 16, color: Colors.grey),

            // Next Reminder Section
            if (nextReminder != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next Reminder:',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (title == 'Blood Pressure') ...[
                      Text(
                        'Start Date: ${nextReminder!['start_date']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        'Scheduled Day: ${nextReminder!['scheduled_day']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ] else if (title == 'Blood Sugar') ...[
                      Text(
                        'Date: ${nextReminder!['start_date']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        'Time: ${nextReminder!['scheduled_time']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ],
                ),
              )
            else
              Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'No Reminder Scheduled',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.blue, size: 30),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AddActivityPage(elderlyId: elderlyId),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
