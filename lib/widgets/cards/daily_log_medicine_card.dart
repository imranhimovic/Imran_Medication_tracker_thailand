import 'package:flutter/material.dart';

class StyledMedicationCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String modeOfIntake;
  final String time;
  final String status;

  const StyledMedicationCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.modeOfIntake,
    required this.time,
    required this.status,
  });

  Color getBorderColor() {
    switch (status.toLowerCase()) {
      case 'taken':
        return const Color(0xFF9FCB7C); // Green
      case 'missed':
        return const Color(0xFFFF8040); // Red-Orange
      case 'late':
        return const Color(0xFFFFD966); // Yellow
      default:
        return Colors.grey;
    }
  }

  String getTagLabel() {
    switch (status.toLowerCase()) {
      case 'taken':
        return 'Taken On Time';
      case 'missed':
        return 'Missed';
      case 'late':
        return '10 Min Late';
      default:
        return 'N/A';
    }
  }

  IconData getTagIcon() {
    switch (status.toLowerCase()) {
      case 'taken':
        return Icons.check_circle;
      case 'missed':
        return Icons.cancel;
      case 'late':
        return Icons.access_time;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color borderColor = getBorderColor();
    final String tagLabel = getTagLabel();
    final IconData tagIcon = getTagIcon();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.image, color: Colors.brown, size: 28),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dosage,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF4B3425),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 16, color: Color(0xFF4B3425)),
                        const SizedBox(width: 4),
                        Text(
                          time,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B3425),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(tagIcon, size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        tagLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

