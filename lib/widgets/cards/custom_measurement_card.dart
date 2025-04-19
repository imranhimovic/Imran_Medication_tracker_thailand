import 'package:flutter/material.dart';
import '../../pages/activity/add_activity_page.dart';
import 'history_box.dart'; // Import the reusable HistoryBox widget
import 'reminder_box.dart'; // Import the reusable ReminderBox widget

class CustomMeasurementCard extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? history;
  final Map<String, dynamic>? nextReminder;
  final int elderlyId;
  final String? latestStatus; // Allow null values

  const CustomMeasurementCard({
    super.key,
    required this.title,
    required this.history,
    required this.nextReminder,
    required this.elderlyId,
    this.latestStatus,
  });

  @override
  State<CustomMeasurementCard> createState() => _CustomMeasurementCardState();
}

class _CustomMeasurementCardState extends State<CustomMeasurementCard> {
  // Method to determine the color based on the latest status
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'unhealthy':
        return Colors.red;
      case 'warning':
        return Colors.yellow;
      default:
        return Colors.grey; // Default color for "Unclassified" or null
    }
  }

  @override
  Widget build(BuildContext context) {
    // Handle null or empty latestStatus
    print(widget.history);
    final String latestStatus = widget.latestStatus ?? 'Unclassified';
    final Color statusColor = getStatusColor(latestStatus);

    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2), // Light background color
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: statusColor,
                        size: 12,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        latestStatus,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 2),

            // LAST MEASUREMENT
            Text(
              '🩺 Last Measurement',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            if (widget.history != null) ...[
              if (widget.title == 'Blood Pressure') ...[
                HistoryBox(
                  title: 'Blood Pressure',
                  value:
                  '${widget.history!['systolic']} SYS / ${widget.history!['diastolic']} DIA / ${widget.history!['pulse']} PULSE',
                  timestamp: widget.history!['timestamp'] ?? 'N/A',
                ),
              ] else if (widget.title == 'Blood Sugar') ...[
                HistoryBox(
                  title: 'Blood Sugar',
                  value: '${widget.history!['sugar_level']} mg/dL',
                  timestamp: widget.history!['timestamp'] ?? 'N/A',
                ),
              ],
            ] else ...[
              const Text('No History Available', style: TextStyle(color: Colors.grey)),
            ],

            const Divider(height: 2),

            // NEXT REMINDER
            Text(
              '⏰ Next Reminder',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (widget.nextReminder != null) ...[
              ReminderBox(
                date: widget.nextReminder!['start_date'] ?? 'N/A',
                time: widget.nextReminder!['scheduled_time'] ?? 'N/A',
              ),
            ] else ...[
              const Text('No reminder set', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Center(
                child: IconButton(
                  icon: const Icon(Icons.add_circle, size: 32, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddActivityPage(elderlyId: widget.elderlyId),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}