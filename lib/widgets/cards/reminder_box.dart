import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReminderBox extends StatelessWidget {
  final String date;
  final String time;

  const ReminderBox({
    super.key,
    required this.date,
    required this.time,
  });

  String _formatDate(String rawDate) {
    try {
      final parsedDate = DateFormat('EEE, dd MMM yyyy HH:mm:ss zzz').parse(rawDate);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return rawDate;
    }
  }

  String _formatTime(String rawDate) {
    try {
      final parsedDate = DateFormat('EEE, dd MMM yyyy HH:mm:ss zzz').parse(rawDate);
      return DateFormat('hh:mm a').format(parsedDate);
    } catch (e) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildInfoTile(
          label: 'Date',
          value: _formatDate(date),
          backgroundColor: const Color(0xFFE3F2FD),
          textColor: const Color(0xFF1565C0),
        ),
        const SizedBox(width: 12),
        _buildInfoTile(
          label: 'Time',
          value: _formatTime(time), // Format from the `date`, not `time` string
          backgroundColor: const Color(0xFFFFF8E1),
          textColor: const Color(0xFFF57F17),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required String label,
    required String value,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
