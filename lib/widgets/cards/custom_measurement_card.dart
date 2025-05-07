import 'package:flutter/material.dart';
import '../../pages/activity/add_activity_page.dart';
import 'reminder_box.dart';

class CustomMeasurementCard extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? history;
  final Map<String, dynamic>? nextReminder;
  final int elderlyId;
  final String? latestStatus;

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
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'very high':
      case 'high':
      case 'unhealthy':
        return const Color(0xFFFF8C6B);
      case 'normal':
      case 'healthy':
        return const Color(0xFF9BB068);
      case 'low':
      case 'warning':
        return const Color(0xFFFDCB26);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String latestStatus = widget.latestStatus ?? 'Not recorded';
    final Color statusColor = getStatusColor(latestStatus);
    final isBloodPressure = widget.title.toLowerCase().contains('pressure');
    final isBloodSugar = widget.title.toLowerCase().contains('sugar');
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmall = screenWidth < 400;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF4B3425), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Status tag
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                    child: Text(
                      latestStatus.isNotEmpty == true
                          ? latestStatus[0].toUpperCase() + latestStatus.substring(1)
                          : 'Unclassified', // Default text in case of null or empty string
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                ),
              ),

              // Action icons
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_note_rounded, color: Color(0xFF4B3425)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddActivityPage(elderlyId: widget.elderlyId),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Color(0xFF4B3425)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddActivityPage(elderlyId: widget.elderlyId),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          /// TITLE
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4B3425),
            ),
          ),

          const SizedBox(height: 6),

          /// HISTORY
          if (widget.history != null) ...[
            if (isBloodPressure)
              Row(
                children: [
                  _buildNumberText('${widget.history!['systolic'] ?? '0'}', 'SYS'),
                  _buildSlash(),
                  _buildNumberText('${widget.history!['diastolic'] ?? '0'}', 'DIA'),
                  _buildSlash(),
                  _buildNumberText('${widget.history!['pulse'] ?? '0'}', 'PUL'),
                ],
              )
            else if (isBloodSugar)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${widget.history!['sugar_level'] ?? '0'}',
                    style: TextStyle(
                      fontSize: isSmall ? 42 : 56,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4B3425),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text(
                      'mg/dL',
                      style: TextStyle(fontSize: 14, color: Color(0xFF4B3425)),
                    ),
                  ),
                ],
              )
          ] else
            const Text('No History Available', style: TextStyle(color: Colors.grey)),

          const SizedBox(height: 5),

          /// NEXT REMINDER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Next Reminder',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B3425),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddActivityPage(elderlyId: widget.elderlyId),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF4B3425)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF4B3425)),
                label: const Text(
                  'View More',
                  style: TextStyle(fontSize: 14, color: Color(0xFF4B3425)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          if (widget.nextReminder != null)
            ReminderBox(
              date: widget.nextReminder!['start_date'] ?? '',
              time: widget.nextReminder!['scheduled_time'] ?? '',
            )
          else
            const Text('No reminder set', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildNumberText(String number, String label) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B3425),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Color(0xFF4B3425)),
        ),
      ],
    );
  }

  Widget _buildSlash() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        '/',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4B3425),
        ),
      ),
    );
  }
}