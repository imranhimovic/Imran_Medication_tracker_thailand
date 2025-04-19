import 'package:flutter/material.dart';

class ReminderBox extends StatelessWidget {
  final String date;
  final String time;

  const ReminderBox({
    super.key,
    required this.date,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date Box
        _buildBox(
          label: 'Date: ',
          value: date,
          color: Colors.blue.shade100,
          textColor: Colors.blue.shade900,
        ),
        const SizedBox(height: 10),
        // Time Box
        _buildBox(
          label: 'Time: ',
          value: time,
          color: Colors.yellow.shade100,
          textColor: Colors.orange.shade900,
        ),
      ],
    );
  }

  Widget _buildBox({
    required String label,
    required String value,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}